# CODESYS

PLC side of the digital twin (CODESYS V3.5 SP21 Patch 5, CODESYS Control Win V3 x64).

| Folder | Project | Status |
| --- | --- | --- |
| `v1/` | `Digital Twins.project` | TCP communication proof of concept. See `v1/README.md`. |
| `v2_cartesian_robot/` | `DigitalTwin_CartesianRobot_Start.project` | Cartesian robot. |
| `v3_articulated_robot/` | `DigitalTwin_ArticulatedRobot_Start.project` | Current phase: 6-axis articulated robot. `pous/` has the ST code as text. |

Open a project with File > Open Project.

`tools/export_pous.py` exports a project's POUs to plain-text `.st` files (headless, see the header of the script).
