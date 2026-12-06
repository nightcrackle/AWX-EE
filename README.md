# AWX-EE

AWX's stock execution environment (`quay.io/ansible/awx-ee:latest`) with ansible-core 2.20.12. AWX 24.6.1 jobs then run without these:

| Warning | Cause | Fix here |
| --- | --- | --- |
| `[DEPRECATION WARNING]: ANSIBLE_COLLECTIONS_PATHS option` | AWX 24.6.1 sets that variable on every job; awx-ee pins ansible-core < 2.19, which deprecates it | ansible-core 2.20, which no longer reads it. AWX sets `ANSIBLE_COLLECTIONS_PATH` to the same paths, so jobs find the same collections |
| `Invalid characters were found in group names but not replaced` | Groups such as `web-servers` or OpenStack inventory groups contain `-` or `.` | `ANSIBLE_TRANSFORM_INVALID_GROUP_CHARS=ignore`: names stay as they are (playbooks that target them keep working), without the warning |
| `Collection community.general does not support Ansible version 2.18.17` | Project syncs install the newest community.general, which needs ansible-core >= 2.19 | ansible-core 2.20 |

## Images

Every push to `main` builds, checks and publishes `ghcr.io/nightcrackle/awx-ee:2.20.12-<run number>`; the run's summary names the tag.
Tags are never reused or floating. CI first runs the same job on the stock image and requires all three warnings, then on the new image and requires none.

## In AWX

1. **Credentials**, only if the image is private: a credential of type *Container Registry* for `ghcr.io` with a GitHub token that has `read:packages`.
2. **Execution Environments → Add**: image `ghcr.io/nightcrackle/awx-ee:2.20.12-<n>`, pull *Missing*, and the registry credential if you made one.
3. Set it on the job templates (or as the organization's default EE).

Project syncs keep using AWX's control-plane EE; this image does not change them.
