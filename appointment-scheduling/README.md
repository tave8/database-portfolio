# Appointment Scheduling

This is an Appointment Scheduling system that has allowed the company to track and organize the increasing complex interactions and states between the appointments and in these appointments, of its customers, sales people, outbounds, sales turned into contracts etc. and how that leads to custom statistics and reports for the administration department and the company's president.

All I was told was "we can't keep on using google calendar, we need our own system".

I have therefore thought and designed the entire system, defining and documenting new concepts.

This system sees this data as the main protagonosts:

- Appointment. An appointment is defined as the smallest logical unit among the series of meaningful interactions that take place between a customer and a sales person. In short, an appointment is simply one phase among the possible phases that can exist between a customer and a sales person.

- Sales person.

- Outbound. An outbound is simply an appointment setter.

- Customer




The system features advanced logic that can be comparable to that of modern calendar and appointment tools.

This system was so successful that it was immediately adopted. 


Validate that the sales person associated with this customer in possibly previous appointments is the same as the sales person that you're wanting to associate now to this same customer, only if previous appointments for this customer exist.

Validate that the phase of the appointment that you're wanting to add is strictly increasing than the maximum of the existing appointment phases for this customer, only if this maximum phase is different than "other" and only if appointments for this customer exist, and so on. 


# Result



# Problem

The company was using third-party calendar tools like Google Calendar, to manage the customer meetings.

The customer meetings were done by sales people and outbounds: The outbounds set and created these meetings, and the sales people actually did these meetings, both in person or via phone. 

The company needed an internal, possibly proprietary system, to manage these meetings.

Why? Well, custom statistics and reports had to be performed on these meetings.

Which sales person made how many customer meetings, what was the X outcome of their N meetings, 

how many of those meetings 

Furthermore, the logic of these meetings was much more complicated than what it seemed at face value.

Here are some examples:

- Once an outbound sets a meeting associating a sales person to a customer, that customer cannot have another sales person working on it. However, 

- Appointments for the same customer can only have strictly increasing "appointment phases", except the phase "other" that appointments for the same customer, can have more of 

- At least 12 checks had to performed, before inserting an appointment

Modelling these relationships was not so straightforward as learning a new API and then accessing an API. This system had to be much more flexible.

The idea of still using a third-party tool, but with an API to access these meetings (for example that of Calendly) was taken into an account.

In the end, 


# Solution