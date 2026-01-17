# Appointment Scheduling

This is an Appointment Scheduling system that has allowed a leading Italian company to track and organize the increasing complex interactions and states between the appointments and in these appointments, of its customers, sales people, outbounds, sales turned into contracts etc. and how that leads to custom statistics and reports used by the administration department and the company's president, to make critical decisions.

This system was so successful that it was immediately adopted by the employees. 

All I was told was "we can't keep on using google calendar, we need our own system".

I have therefore thought and designed the entire system, defining and documenting new concepts and terminology.

This system sees this data as the main protagonists:

- Appointment. An appointment is defined as the smallest logical unit among the series of meaningful interactions that take place between a customer and a sales person. In short, an appointment is simply one phase among the possible phases that can exist between a customer and a sales person.

- Sales person. A sales person is responsible for visiting or calling the customer and keeping track of the states of each appointment. 

- Outbound. An outbound is simply an appointment setter. They create new appointments, associating a sales person and a customer. This way, each sales person knows their appointments.

- Customer. In this case a customer was represented by a simple phone number, because no additional information was necessary.

The system allows each sales person and outbound to see their own stats, so additional access control mechanisms had to be implemented at the UI and backend level, so that each account's role could only see their own reports and no one else's.



# Result

For the company, this means:

- No dependency on third-party tools
- Greater control and flexibility over its own data
- No more appointments scattered across calendar tools
- Transparency over who has done what, how much and how it went
- I don't know exactly but I can only imagine how much money and time was saved in coordination overhead, manual errors, lack of the big picture and lack of any report or metric at all 

For the employees, this means:

- Peace of mind
- Organized work
- Clarity: I know what I've done, when, and how it went


# Problem

The company was using third-party calendar tools like Google Calendar, to manage the customer meetings.

From now on, I will refer to these customer meetings simply as appointments.

The appointments were done by sales people and outbounds: The outbounds set and created these appointments, and the sales people actually did these appointments, both in person or via phone. 

The company needed an internal, possibly proprietary system, to manage these appointments.

Why? Well, custom statistics and reports had to be performed.

Which sales person made how many appointments, what was the X outcome of their N appointments, what was the total amount of the Y outcome this month and how did it compare to that of last month, and so on.  

Therefore, the logic was non-trival. Here are some examples:

- Once an outbound sets a meeting associating a sales person to a customer, that customer cannot have another sales person working on it. However, 

- Appointments for the same customer can only have strictly increasing "appointment phases", except the phase "other" that appointments for the same customer, can have more of 

- At least 12 checks had to performed, before inserting an appointment

Modelling these relationships was not so straightforward as learning a new API and then accessing an API. This system had to be much more flexible.

The idea of still using a third-party tool, but with an API to access these appointments (for example that of Calendly) was taken into an account.

In the end, I suggested to create a propriety, 100% customized system, so we could do whatever we want with that data, we can analyze it and store it based on the company's real needs, not based on what any API has imposed and having to fit ourselves into that.

# Solution




Validate that the sales person associated with this customer in possibly previous appointments is the same as the sales person that you're wanting to associate now to this same customer, only if previous appointments for this customer exist.

Validate that the phase of the appointment that you're wanting to add is strictly increasing than the maximum of the existing appointment phases for this customer, only if this maximum phase is different than "other" and only if appointments for this customer exist, and so on. 