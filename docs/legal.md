# Legal model: parent-first

## The idea

The parent is the customer and the account owner. A parent creates the family account, gives written consent, sets the kid's controls, and can see, copy or delete everything at any time. The kid uses the app inside the limits the parent set.

## What this does and does not do

Kids' privacy laws (federal COPPA and the newer state laws) put duties on whoever runs the app. A parent's signature cannot take those duties off Kreate. What parent-first does is make Kreate much easier to defend and cheaper to review:

- **Consent:** many state laws for minors mainly require a parent's consent. Kreate is built around getting it and stores a record (`consents` table: who, what statements, which policy version, when).
- **Content:** posts and idea drops wait for parent approval by default (`approve_posts`). The three-line format limits what can be said.
- **Data:** very little is collected. No location, no addresses, no direct messages, no ads, no selling data.
- **Control:** the parent can delete the kid's data or revoke consent, which erases the family's data.

## Still needed before real kids use it

1. One review by a children's privacy lawyer, at a flat fee: the app, Terms, Privacy Policy and consent wording.
2. Real parent verification (for example, a small card check or ID check through a provider) instead of a checkbox.
3. A Terms of Service and Privacy Policy, versioned, with the version saved on each consent.
4. A moderation plan for approved public posts (community flagging, 24-hour review).

## Sources

- FTC amended COPPA Rule (April 2025): https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule
- Youth online safety state law tracker: https://www.orrick.com/en/Insights/Youth-Online-Safety-Laws-US-State-Law-Tracker
- Children's online privacy in 2026: https://www.loeb.com/en/insights/publications/2026/06/childrens-online-privacy-2026-state-app-store-design-code-and-social-media-laws
