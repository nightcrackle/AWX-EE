# quay.io/ansible/awx-ee:latest of 2026-05-19, pinned so a rebuild cannot change the base under AWX.
FROM quay.io/ansible/awx-ee:latest@sha256:eaab9b09f731e3561ee0d932123a9971c76095555520f71da7ff4f2d433b4c99

USER root

# awx-ee pins ansible-core<2.19. 2.19 removed ANSIBLE_COLLECTIONS_PATHS, so the copy AWX 24.6.1 still sets
# is ignored rather than deprecated, and current community.general (>=2.19) is supported.
RUN /usr/bin/python3.12 -m pip install --no-cache-dir ansible-core==2.20.12 \
 && ansible --version | grep -F 'core 2.20.12'

# AWX 24.6.1 sets only the plural variable for inventory updates; this keeps their project collections found.
# Jobs are unaffected: AWX sets the singular variable for them, which overrides this.
ENV ANSIBLE_COLLECTIONS_PATH=/runner/requirements_collections:~/.ansible/collections:/usr/share/ansible/collections:/usr/share/automation-controller/collections \
    ANSIBLE_TRANSFORM_INVALID_GROUP_CHARS=ignore

USER 1000

LABEL org.opencontainers.image.source=https://github.com/nightcrackle/AWX-EE
