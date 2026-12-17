---
name: exam-review-notes
description: Create exam-oriented revision notes from lecture transcripts, slides, past exams, prior notes, and homework sets. Use when asked to organize 期末复习笔记 or exam-oriented 讲义, identify exam focus and teacher signals, select content by exam probability and knowledge dependencies, complete derivations, and cover all homework problems.
---

# Exam Review Notes

## Overview

Produce exam-oriented revision notes that prioritize likely-tested material and explain it clearly. This skill owns the exam-specific decisions: material coverage (including past exams and homework), exam-signal analysis, content triage, depth allocation, and homework treatment. Delegate writing, narrative, layout, and source-fidelity rules to the existing skills instead of duplicating them.

## Composition

- Load the `writer` skill with primary type `textbook` (`references/types/textbook.md`, section "Chinese course notes and revision handouts"). Add the `derivation-analysis` lens for formula- or proof-heavy courses. Choose the format from the existing document or user template; for a new Chinese Typst handout load `references/format-integrations/scholia-typst.md` and `references/formats/typst.md`. Use `latex-compile` for LaTeX builds.
- Load the `lecture-notes-enhancement` skill for cross-referencing transcripts, slides, and existing notes, its source caveats, scope of supplements, and parallel analysis rules.
- If the course directory contains a course-specific prompt or instructions file (e.g. `复习笔记/prompt.md`), follow it together with this skill; its specific rules override general defaults.
- Keep exam-specific rules here; do not add them to `writer` or `lecture-notes-enhancement`.

## Materials

Collect and read all of:

- all lecture transcripts, including the final Q&A session;
- course slides;
- past exam papers;
- past revision notes and recorded exam experience;
- all homework problems for the current term and any supplied solutions.

Treat the teacher's actual exposition as authoritative and apply the source-role, caveat, and scope rules of `lecture-notes-enhancement`; do not restate them here.

Access homework sites or course platforms with the opencli browser running in the background. Confirm access conditions such as login state and fetch every assignment; check completeness. If some assignments cannot be accessed, state explicitly which ones.

If official homework solutions exist, use them for verification. Without official solutions, solve independently and check correctness; label the derived answer as your own and never as official.

## Exam focus

Extract signals from every session and link them across lectures:

- explicit statements that something will or will not be tested;
- teacher wording such as 掌握, 重点, 记住, 理解, 了解;
- content repeatedly emphasized, explained in detail, explicitly distinguished, or derived;
- topics raised again in the Q&A session;
- past-exam topics and how the teacher treated them this year;
- knowledge points, question types, methods, and required calculations or derivations in this term's homework.

Signals may cross sessions: a later Q&A or review session may point back to an earlier lecture or event. Analyze only after reading all materials rather than treating each session in isolation.

Interpret wording in context rather than mechanically. In courses where this pattern is observed (e.g. 音乐与数学): 掌握 is a strong exam signal; 理解 often marks a prerequisite rather than a direct question; 了解 usually has low probability. Confirm against past exams, this year's lecture emphasis, and the Q&A.

Distinguish explicit exam information, strong hints, and general speculation. Do not treat all taught content or every past-exam topic as this year's focus.

Homework has high reference value, especially where past exams show exam questions correlate with homework. Cover not only the knowledge points but also how questions are posed, which methods are required, and what calculations or derivations are expected. Give homework-related points high priority even when classroom emphasis was weak, if exam evidence supports it.

For important judgments, record the basis: teacher wording, session or Q&A, past-exam source; add a transcript timestamp or slide page when available.

## Content selection

Classify lecture material into core knowledge points, background taught for understanding, examples/popular science/extensions, and weakly exam-related content. Popular-science material can still be tested; judge it by wording, emphasis, purpose, and past exams.

Exam probability and knowledge dependencies jointly determine what to retain:

- Low exam probability but a prerequisite for a likely-tested topic: keep it and explain only the necessary part.
- Low exam probability and no later topic depends on it: compress or omit.
- Do not keep large amounts of content merely for completeness when it is unrelated to the exam and does not help understand likely-tested material.

## Organization and depth

Follow `lecture-notes-enhancement` and the writer rules for opening concept grouping and logical section organization.

Allocate depth by exam likelihood and prerequisite role:

- explicit, high-probability, or homework-important topics: explain concepts, principles, calculation methods, derivations, and typical worked examples;
- possibly tested topics: cover core content and necessary solution methods;
- 理解/了解-only content without other signals: give a brief necessary explanation;
- low-probability content that is not a prerequisite: omit.

Depth is not distributed evenly; it serves review needs and may narrow the scope of low-priority topics without dropping steps needed for retained reasoning.

Select representative homework problems as body examples when they reflect the teacher's testing style, clarify an abstract concept, or demonstrate a method; connect each example to its knowledge point.

## Derivations and explanation

Complete explanations and derivations for content retained at detailed depth to the standard defined by `lecture-notes-enhancement` and the writer `derivation-analysis` lens, including permitted supplements, scope boundaries, and labeling reconstructions.

## Homework section

Place a separate homework section at the end covering every homework problem of the term, not a selection. For each problem:

- retain the full statement and conditions needed to solve it;
- identify the knowledge points involved;
- explain the solution approach and methods used;
- give a complete, accurate, no-skip solution;
- state its exam reference value when there is evidence.

If a problem is already fully explained as a body example, link or cross-reference it rather than repeating the solution. Verify against official solutions when available; otherwise solve independently and label the answer as your own.

## Workflow

1. Acquire and read all transcripts, slides, past papers, prior notes, and this term's homework.
2. Extract exam signals from every session and the Q&A, building cross-session links.
3. Analyze homework knowledge points, question types, and methods; combine them with signals to judge exam focus.
4. Analyze dependencies between knowledge points; decide what to explain in detail, briefly, or omit.
5. Write the notes, completing explanations and derivations, and place suitable homework problems as body examples.
6. Add the homework section covering the remaining problems.
7. Verify against source materials: exam focus not missed; all homework covered; important topics fully explained; derivations and solutions accurate and no-skip; omitting low-priority content caused no knowledge gap; no unnecessary outside content.

## Parallel execution

Use subagents for independent acquisition, analysis, and drafting tasks. Apply the dependency, non-overlap, and upstream-input rules defined in `lecture-notes-enhancement`'s parallel dispatch section. Run browser-based homework access in the background with opencli.
