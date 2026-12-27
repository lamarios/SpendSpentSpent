package com.ftpix.sss.models;

import java.util.List;

/** How many expenses a merge renamed, and their previous notes to undo it. */
public record NoteMergeResult(int renamed, List<NoteChange> changes) {}
