# Itinerary preview and edit modes

## Goal

Separate read-only itinerary preview from route editing, with wider horizontal detail and more vertical spacing between timeline entries.

## Requirements

- The trip itinerary list has distinct preview and edit modes and opens in preview mode.
- Preview mode hides the left reorder handle and the three controls for moving an itinerary item to another day.
- Preview mode uses the available horizontal space to show more itinerary information and increases vertical spacing between timeline entries.
- Edit mode keeps the existing reorder and move-between-days controls; existing route detail editing behavior remains unchanged.
- Switching modes does not change shared place identity or per-day activity data.
- Preview/edit labels, mode controls, tooltips, and empty states use the app's localization resources.

## Acceptance Criteria

- [ ] Opening the trip itinerary list shows the preview with no reorder or move-to-day controls.
- [ ] The preview timeline shows more information horizontally and has visibly larger spacing between entries.
- [ ] Entering edit mode exposes the existing reorder and move-to-day controls.
- [ ] Switching modes does not change route order, day assignment, shared place, or ticket data.
- [ ] Existing route detail editing continues to work as before.

## Notes

- Keep `prd.md` focused on requirements, constraints, and acceptance criteria.
- Lightweight tasks can remain PRD-only.
- For complex tasks, add `design.md` for technical design and `implement.md` for execution planning before `task.py start`.
