# Open questions
Neighbours: [index](../PRD.md) | [previous](6-deferred.md)

- Exact log field names per tool/version must be verified on real installs (task 04). Secondhand research: `reference/provider-research.md`.
- Undocumented Claude usage endpoint: exact URL, response shape and plan field. Confirm in task 04, and handle breakage gracefully (fall back to the estimate).
- Token budgets per plan for the estimate fallback are unpublished. Make them user-editable in settings and label the number "estimate".
- Employee monitoring law: the README must tell team admins to inform members (notice/consent, e.g. GDPR). We don't give legal advice; titles can be switched off.
- Presence idle timeout: default 3 min since the last log write. Tune after use.
