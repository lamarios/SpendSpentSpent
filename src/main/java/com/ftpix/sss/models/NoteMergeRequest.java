package com.ftpix.sss.models;

import java.util.List;

/**
 * Renames the notes of a category whose body (the note without its tags) is one of from, or to
 * itself, to to. Tags are kept.
 */
public record NoteMergeRequest(long categoryId, List<String> from, String to) {}
