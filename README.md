\# Lostify — Software Maintenance and Configuration Management



\## Project Overview



This repository is prepared for the TMA4093 Software Maintenance and Configuration Management assessment at Universiti Malaysia Sarawak (UNIMAS).



The project focuses on simulating four types of software maintenance and applying Software Configuration Management (SCM) procedures to an existing Flutter application called Lostify.



\## Original System



\- Application: Lostify

\- Technology: Flutter, Dart and Supabase

\- Original repository: https://github.com/jadejerr/lostify

\- Original baseline commit: a03e418

\- Baseline version: v1.0

\- Planned final version: v1.1



All credit for the original application belongs to its original developers.



\## Change Requests



| CR ID | Maintenance Type | Description                                                         |

|-------|------------------|---------------------------------------------------------------------|

| CR-01 | Corrective       | Improve password reset error messages                               |

| CR-02 | Adaptive         | Adapt Android media permissions to system photo picker requirements |

| CR-03 | Perfective       | Display bottom navigation labels                                    |

| CR-04 | Preventive       | Dispose of registration text controllers                            |



\## Team Responsibilities



| Member   | Responsibility                        |

|----------|---------------------------------------|

| Member 1 | SCM Manager and Repository Management |

| Member 2 | Corrective Maintenance                |

| Member 3 | Adaptive Maintenance                  |

| Member 4 | Perfective Maintenance                |

| Member 5 | Preventive Maintenance                |

| Member 6 | Quality Assurance and Documentation   |



\## Repository Structure



\- `lostify/` — Original application source code

\- `docs/assignment/` — Assignment documentation

\- `docs/project/` — Project documentation

\- `evidence/CR-01/` — Corrective maintenance evidence

\- `evidence/CR-02/` — Adaptive maintenance evidence

\- `evidence/CR-03/` — Perfective maintenance evidence

\- `evidence/CR-04/` — Preventive maintenance evidence

\- `evidence/audit/` — SCM and configuration audit evidence



\## Branch Naming Convention



\- `main`

\- `scm/repository-setup`

\- `cr-01/corrective-password-reset`

\- `cr-02/adaptive-android-media`

\- `cr-03/perfective-navigation-labels`

\- `cr-04/preventive-controller-disposal`



\## SCM Workflow Rules



1\. All maintenance changes must be associated with an approved change request.

2\. Members must work on their assigned branches.

3\. Direct pushes to the main branch are not allowed under the team's SCM policy.

4\. Commit messages must include the relevant CR ID.

5\. All changes must be submitted through pull requests.

6\. Each maintenance pull request requires at least one independent peer approval.

7\. All review comments must be resolved before merging.

8\. Only the SCM Manager is authorised under the team's policy to merge approved pull requests.

9\. Force pushes and deletion of the main branch are prohibited.

10\. Maintenance and verification evidence must be recorded.



\## Branch Protection Limitation



Branch protection rules have been configured for the main branch. However, due to GitHub plan limitations for private repositories, these rules are not automatically enforced. All members must follow the SCM procedures manually.



\## Version Identification



| Version | Description                                                              |

|---------|--------------------------------------------------------------------------|

| v1.0    | Original system baseline before maintenance                              |

| v1.1    | Planned final version after approved maintenance and configuration audit |

