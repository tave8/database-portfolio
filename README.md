# Database Portfolio

Welcome to my Database Portfolio!

It's easy to navigate:

- Each folder is a project / problem I've solved

- Each project has its own documentation and code



# Usage

Keep in mind: These projects are part of a bigger system in a company I worked for.

Therefore for the queries to be run, I should re-create the entire company's database with dummy data and different identifiers, also considering front-end and back-end implementation details!

You can imagine that this is very time-consuming. Therefore you will find the queries without possibility to be run on real data.

Of course, the identifiers (columns, tables) have been changed and sensitive data anonymized.

You can trust that these queries are still in production. 

If you need more proof, I will explain you every line of code that I wrote and why, if you have the time for that.

# Projects

## Appointment Scheduling

[See project](./appointment-scheduling)

- Proprietary, 100% custom system for scheduling appointments
- Available time slot finder with conflict detection
- Stats and reports based on account's role



# Run

```
$ py run-query.py ./appointment-scheduling/queries/demo.sql
```