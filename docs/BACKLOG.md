# Backlog and sprints

The team did not keep this backlog in a tool during the project. It was written on
22 December 2026 from the delivered features and the Git history. The dates are those of
the commits. The points (Fibonacci scale) are estimates made afterwards, to be reviewed
by the team.

Priorities: **M** must have, **S** should have, **C** could have.

## User stories

| Id | As a… | I want to… | So that… | Priority | Points | Sprint |
|---|---|---|---|---|---|---|
| US-01 | student | register with my school address, confirmed by a code | only EMSI students join | M | 8 | 1, 3 |
| US-02 | student | sign in and stay signed in safely | I do not type my password each time | M | 5 | 1, 2 |
| US-03 | student | manage my profile and my vehicles | others know who they travel with | M | 5 | 1, 3 |
| US-04 | driver | publish a ride offer with its price, seats and time | I share my costs | M | 8 | 1 |
| US-05 | passenger | publish a ride request | a driver can find me | M | 5 | 1 |
| US-06 | passenger | accept an offer | my seat is booked | M | 8 | 1 |
| US-07 | participant | chat inside a ride | we agree on the details | M | 5 | 1 |
| US-08 | student | import my timetable from a photo | rides match my classes | S | 13 | 1, 3 |
| US-09 | driver | edit, cancel and move a ride forward | passengers know its real state | M | 8 | 2 |
| US-10 | student | sign in with my fingerprint | access is faster | C | 5 | 2 |
| US-11 | passenger | see the driver's position live | I know when to go out | S | 8 | 3 |
| US-12 | student | receive notifications on my phone | I do not miss an answer | S | 8 | 3 |
| US-13 | participant | split the fuel cost and rate the ride | sharing is fair | S | 8 | 3 |
| US-14 | student | report a problem | the community stays safe | M | 3 | 3 |
| US-15 | administrator | handle reports and suspend an account | abuse is stopped | M | 13 | 3 |
| US-16 | student | reset a forgotten password | I get my account back | M | 5 | 3 |
| US-17 | student | switch between passenger and driver | I only see what concerns me | S | 8 | 4 |
| US-18 | team | test each change automatically | errors are found before merging | M | 8 | 5 |
| US-19 | team | start everything with one command | anyone can run the project | M | 5 | 5 |
| US-20 | team | install a version in staging, then production | a release is repeatable and reversible | M | 13 | 5 |
| US-21 | team | see the state, speed and logs of the application | a failure is noticed and explained | M | 8 | 5 |
| US-22 | team | measure code quality | problems are fixed early | S | 5 | 5 |

## Acceptance criteria of the main stories

**US-01 Register**
- An address outside `@emsi-edu.ma` is refused.
- The account is only created with the 6-digit code sent by email, valid 15 minutes.

**US-06 Accept an offer**
- The number of free seats goes down by one.
- Two passengers cannot take the same last seat.
- The driver receives a notification.

**US-15 Handle reports**
- A student account is refused by the administration API.
- A suspended account loses its open sessions at once.
- Each decision is written in the audit log with its reason.

**US-20 Install a version**
- The same images go to staging, then to production.
- A version that does not start is replaced by the previous one, without interruption.

## Sprints

| Sprint | Dates | Goal | Stories |
|---|---|---|---|
| 1 | 2–8 November | Publish, accept and discuss a ride | US-01 to US-08 (first versions) |
| 2 | 9–15 November | Ride life cycle and safe sessions | US-02, US-09, US-10 |
| 3 | 16–24 November | Administration, notifications, end of ride | US-01, US-03, US-08, US-11 to US-16 |
| 4 | 25 November – 18 December | New design and Railway deployment | US-17 |
| 5 | 22 December | DevOps chain | US-18 to US-22 |

## Definition of done

- The code is on its own branch and a teammate approved the pull request.
- The tests pass and new behaviour has a test.
- The documentation is up to date and no secret is in Git.
