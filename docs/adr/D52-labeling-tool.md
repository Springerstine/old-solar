# D52. Labeling tool

- Status: Decided on 25 Nov 2026. Design Spec v0.8.1.
- Selection: Label Studio in a throwaway local container. The container has no network. Delete the container and its data volume after export.

Meaning: You label in a local container with no network. After export, the labels enter the store as compressed items. You then delete the container and its data volume.

Source: D52 decision in the v0.8.1 note, 25 Nov 2026. This file records the decision. It is not a copy of the spec.
