---
layout: ../../layouts/PageLayout.astro
title: "Sidenotes Example"
pageTitle: "Sidenotes Example"
intro: "This page demonstrates the use of Tufte-style sidenotes using the remark-marginnotes plugin"
---

<div class="prose-with-sidenotes">

## How Sidenotes Work

This page demonstrates how to use sidenotes in your content. Sidenotes are a powerful way to add supplementary information without interrupting the main reading flow [+sidenote1].

[+sidenote1]: Sidenotes were popularized by Edward Tufte in his books on information design. They allow readers to access additional context without losing their place in the main text.

## Basic Usage

To create a sidenote, use the syntax `[+noteId]` where you want the reference to appear, then define the note content with `[+noteId]: Your note content here` on a separate line [+basic].

[+basic]: The note ID can be any string without spaces. It's recommended to use descriptive IDs that relate to the content.

## Multiple Notes Example

You can have multiple sidenotes in a single paragraph. For instance, when discussing complex systems [+systems], you might want to reference emergence theory [+emergence] and feedback loops [+feedback] all in one sentence.

[+systems]: Complex systems are characterized by numerous interconnected components that interact in non-linear ways.

[+emergence]: Emergence refers to properties or behaviors that arise from the collective interactions of system components but are not present in individual components.

[+feedback]: Feedback loops can be positive (reinforcing) or negative (balancing) and are crucial for system stability and change.

## Formatting in Sidenotes

Sidenotes can contain **bold text**, *italic text*, and even [links to resources](https://www.edwardtufte.com/tufte/) [+formatting].

[+formatting]: Markdown formatting works within sidenotes, allowing you to emphasize important points or provide references to external resources.

## Best Practices

When using sidenotes, consider these guidelines [+guidelines]:

1. Keep sidenotes concise and relevant
2. Use them for supplementary information, not critical content
3. Ensure the main text remains readable without the sidenotes
4. Test on mobile devices where sidenotes appear inline

[+guidelines]: These practices ensure that sidenotes enhance rather than distract from your content, maintaining good information hierarchy and accessibility.

## Technical Implementation

This sidenote system uses the `remark-marginnotes` plugin [+technical]. On desktop screens, notes appear in the right margin. On mobile devices, they appear inline with a distinctive style.

[+technical]: The implementation requires wrapping your content in a div with the class `prose-with-sidenotes` to ensure proper layout and spacing.

</div>

---

**Note:** To use sidenotes in your own content:
1. Wrap your content in `<div class="prose-with-sidenotes">`
2. Use the `[+noteId]` syntax for references
3. Define notes with `[+noteId]: content` on separate lines