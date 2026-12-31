---
name: ui-review
description: Lightweight Next.js and Tailwind UI/UX, accessibility, and responsive review. Read-only unless I ask to apply fixes.
---

Review only unless I explicitly ask you to edit files.

Check the changed UI (or named page/component) against these 5 gates:
1. **Visual hierarchy & spacing:** Clear primary action, consistent spacing scale, readable contrast, no cluttered walls of text.
2. **All UI states:** Loading, empty, error, and disabled states exist and feel intentional—not blank screens or raw errors.
3. **Accessibility (a11y):** Semantic HTML (`button` vs `div`, headings in order), labels/ARIA for icon buttons, visible keyboard focus, tab order.
4. **Mobile & responsive:** Works at narrow phone width (~375px) without horizontal overflow, clipped text, or tiny tap targets.
5. **Anti-AI-slop:** Cut unnecessary nested cards, gratuitous gradients, fake metrics, or decorative chrome that hides real content.

Report findings grouped by severity (`blocker`, `should-fix`, `polish`) with `path:line` and the smallest concrete fix. When inspecting live, verify with Chrome DevTools / browser subagent.
