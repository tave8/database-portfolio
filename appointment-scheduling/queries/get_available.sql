--  tutti i possibili orari di un qualsiasi giorno,
-- a 15 min alla volta
  
WITH RECURSIVE Q1_1 AS (
    SELECT 
        CASE
                WHEN %(time_possib_start)s IS NULL THEN '08:00:00'
                ELSE %(time_possib_start)s 
        END 
                AS time
    UNION ALL
    SELECT 
        -- start previous
        -- ADDTIME(
        --    time, 
        --     CASE WHEN :time_interval IS NULL THEN '00:15:00' 
        --          ELSE :time_interval 
        --     END 
        -- ) 
        -- end previous
        -- start new
        time + COALESCE(%(time_interval)s::interval, '00:15:00'::interval)
        -- end new
    FROM Q1_1 
    WHERE 
        time <  (CASE 
                        WHEN %(time_possib_end)s IS NULL THEN '20:00:00' 
                        ELSE %(time_possib_end)s 
                   END)  
),
 
-- durata dell'appt standard, in minuti
-- (esempio: 60 min)

Q0_1 AS (
        SELECT 
            (CASE
                WHEN %(min_appt_duration)s IS NULL THEN 60
                ELSE %(min_appt_duration)s 
            END) 
                AS appt_duration
),

-- durata dell'appt standard, in diversi formati/tempi, 
-- a partire dalla durata appt std in minuti

Q0 AS (
        SELECT 
            -- durata appt std in minuti
            appt_duration
                AS min_appt_duration,
            -- durata appt std in secondi
            (appt_duration * 60)
                AS appt_duration_sec
        FROM 
            Q0_1
),


/*
ORARI POSSIBILI

orario_possib_inizio | orario_possib_fine
---------------------------
  16:00:00       17:00:00
  
*/

-- tutti gli orari possibili, con 
-- la loro durata standard 
-- "possib" significa possibile,
-- quindi ad esempio, orario possibile inizio
-- significa che e' uno di tutti i possibili orari
Q1 AS (
        SELECT 
                time
                        AS start_time,
                -- aggiungi durata default (1 h)
                -- 60 = si riferisce a 60 min
                ADDTIME(
                    time, 
                   (SELECT SEC_TO_TIME(appt_duration_sec) FROM Q0) 
                ) 
                        AS end_time
        FROM 
                Q1_1
        -- gli orari disponibili devono essere sempre 
        -- minori o uguali delle 20:00:00 (8pm)
        WHERE
                ADDTIME(time, (SELECT SEC_TO_TIME(appt_duration_sec) FROM Q0)) <= 
                (CASE 
                        WHEN %(time_possib_end)s IS NULL THEN '20:00:00' 
                        ELSE %(time_possib_end) 
                   END)
),
 

-- CASO: ho l'id dell'appt, devo trovare prima il commerciale
-- associato all'appt
-- passi: id_appt -> trova id_commerciale -> trova orari del commerciale
-- in poche parole, trova tutti gli altri appointments, in piu questo, 
-- del commerciale associato all'appuntamento in input

Q2_0 AS (
        SELECT 
                B.id
                        AS id,
                B.appt_time
                        AS appt_time,
                B.appt_duration
                        AS appt_duration
        -- BUG RISOLTO: non avevo filtrato gli appt per la data appt 

        -- tutta questa parte vuole dire:
        -- dato un id_appt, trova quell'appt 
        -- poi trova tutti gli appt (incluso questo)
        -- che hanno lo stesso commerciale dell'appt
        -- appena trovato 
        FROM
                appointments A
        JOIN
                appointments B
                ON B.salesperson_id = A.salesperson_id
                -- il bug era qui: mi ero dimenticato di filtrare dentro
                -- gli appt per la data appt
                AND B.appt_date = %(appt_date)s
        WHERE
                A.id = %(appt_id)s
),

-- tutti gli orari (di inizio) ela durata 
-- occupati dal 
-- commerciale in input, nella data in input

-- CASO: ho gia' il commerciale

Q2_1 AS (
    SELECT 
        id,
        appt_time,
        appt_duration
    FROM
        appointments
    WHERE
        salesperson_id = %(salesperson_id)s
        AND appt_date = %(appt_date)s
),

-- selezione uno dei due, in base a se 
-- ho l'id dell'appuntamento o gia l'id commerciale

Q2_2 AS (

        -- seleziona questa se parto dall'id dell'appuntamento,
        -- e quindi bisogna prima ricavare l'id del commerciale
        SELECT 
                id,
                appt_time,
                appt_duration
        FROM
                Q2_0
        WHERE
                %(find_salesperson_from_appt)s = true

        UNION ALL 

        -- seleziona questa se parto dall'id del commerciale
        SELECT 
                id,
                appt_time,
                appt_duration
        FROM
                Q2_1
        WHERE
                %(find_salesperson_from_appt)s = false
),


-- escludi il range di orario di un appt, solo se e' stato specificato 
-- di rimuovere anche quell'appt dagli. 
-- questo serve ad esempio quando si sta modificando un appt,
-- e si vuole fare in modo che si possa scegliere di nuovo 
-- l'orario di questo stesso appt che si sta modificando, 
-- e allo stesso momento, non permettere a nessun altro di 
-- aggiungere appt nello stesso orario (perche gli viene detto che e' gia preso) 

Q2_3 AS (
        SELECT 
               *
        FROM
                Q2_2
        WHERE
                (CASE 
                        WHEN %(include_appt_time_as_available)s = true 
                                THEN (
                                      -- rimuovi l appt il cui id e stato specificato
                                      -- rimuovere questo appt significa dire al resto dell algoritmo
                                      -- che questo appt non esiste, che a sua volta si assume
                                      -- venga interpretato come "l orario non e stato preso"
                                      -- che a sua volta si interpreta come "l orario e disponibile"
                                      
                                      id NOT IN (%(appt_id_whose_time_make_available)s)  
                                ) 
                        ELSE true 
                END)
),


/*

ORARI appointments 
-- l'ora inizio e l'ora fine di ogni orario di inizio
-- del commerciale in input, nella data in input
-- o del commerciale ricavato dall'appt in input

orario_appt_inizio | orario_appt_fine
---------------------------
  13:45:00       14:45:00

*/


Q2 AS (
   SELECT
        id,
        appt_time 
                AS start_time,
         -- assume che durata_appt indichi i minuti,
         -- quindi trasforma i minuti in secondi
        ADDTIME(appt_time, SEC_TO_TIME(appt_duration * 60)) 
                AS end_time
   FROM
      Q2_3
),


/*

*/


/*
affinche' un orario sia classificato 
come disponibile, per il commerciale 
e data in input:
- ogni qualsiasi orario tra tutti possibili, 
non deve essere incluso tra 
un qualsiasi orario di inizio e fine
del commerciale e data in input
- questo orario deve avere una distanza 
dal prossimo orario di inizio occupato, 
di almeno 1 ora
*/

-- ogni orario possibile, e' disponibile?

Q3 AS (
      SELECT 
        X.start_time
                AS time_possib_start,
        X.end_time
                AS time_possib_end,
        (CASE 
                
                WHEN 
                       EXISTS ( 
                             SELECT * FROM Q2 Y 
                             WHERE    

                                     -- caso 1:
                                     /*       
                                                            x1              x2
                                        POSSIB (X):         |---------------|

                                        APPT (Y):      |-----------|
                                                      y1         y2
                                     */
                                     (Y.start_time < X.start_time AND Y.end_time > X.start_time)




                                     -- caso 2
                                     /*       
                                                            x1              x2
                                        POSSIB (X):         |---------------|

                                        APPT (Y):                       |-----------|
                                                                       y1         y2
                                     */
                                     OR (Y.start_time < X.end_time AND Y.end_time > X.end_time)




                                     -- caso 3
                                     /*       
                                                            x1                   x2
                                        POSSIB (X):         |--------------------|

                                        APPT (Y):               |-----------|
                                                                y1         y2
                                     */
                                     OR (
                                        (Y.start_time < X.end_time AND Y.start_time > X.start_time)
                                        AND (Y.end_time < X.end_time AND Y.end_time > X.start_time)
                                      )




                                     -- caso 4
                                     /*       
                                                              x1         x2
                                        POSSIB (X):           |----------|

                                        APPT (Y):             |----------|
                                                              y1        y2
                                        APPT (Y):             |-------------------|
                                                              y1                 y2
                                        APPT (Y):      |-----------------|
                                                       y1               y2
                                        APPT (Y):         |-------------------|
                                                         y1                  y2
                                     */
                                     OR (Y.start_time <= X.start_time 
                                          AND Y.end_time >= X.end_time)


                                     -- puoi aggiungere un altro caso pertinente qui
                         )
                        
                        THEN false -- significa: questo range di orario possibile e disponibile: NO
                ELSE true -- significa: questo range di orario possibile e disponibile: SI 
        END) 
                AS available
      FROM 
          Q1 X
),

-- aggiungi campi di comodita'/non formali/non necessari

Q4_1 AS (
        SELECT 
                *,
                
                (SELECT min_appt_duration FROM Q0) 
                        AS min_appt_duration,
                
                -- esempio: 08:30
                TIME_FORMAT(time_possib_start, '%H:%i') 
                     AS time_possib_start_no_sec,
                
                -- esempio: 08:30
                TIME_FORMAT(time_possib_end, '%H:%i') 
                     AS time_possib_end_no_sec
                     
        FROM 
                Q3
),


Q4 AS (
    SELECT
        *,
        -- esempio: 08:30-09:30
        CONCAT(
            time_possib_start_no_sec, 
            ' - ', 
            time_possib_end_no_sec
         )
             AS time_possib_label,
        
        -- esempio: 08:30-09:30 (60 min)
        CONCAT(
            time_possib_start_no_sec, 
            ' - ', 
            time_possib_end_no_sec,
            ' ',
            '(', 
            (SELECT min_appt_duration FROM Q0), 
            ' min)'
         )
             AS time_possib_with_min_appt_duration_label,
        
        -- esempio: (60 min)
        CONCAT(
                '(', 
                (SELECT min_appt_duration FROM Q0), 
                ' min)'
        )
                AS appt_min_duration_label    
    FROM
        Q4_1
)



SELECT * 
FROM Q4
ORDER BY 
        time_possib_start ASC,
        time_possib_end ASC