# Project 8: Multi-Application HTTPS Gateway with Certificate Rotation

One Nginx HTTPS gateway routes /static/, /apache/ and /php/ to three backends.

## Folder structure

| Folder | Purpose |
| --- | --- |
| terraform/ | AWS infrastructure (network, gateway and backend modules) |
| ansible/ | Inventory, roles and playbooks |
| scripts/ | Deploy, verify, rotate, destroy and certificate check |
| screenshots/ | Evidence |
| docs/ | Diagrams and notes |
| report/ | Final PDF report |
