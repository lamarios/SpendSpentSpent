package com.ftpix.sss.models;

/**
 * Renames the notes whose body (the note without its tags or currency conversions) is from to to,
 * in one category or in every category when categoryId is null. Tags and conversions are kept.
 */
public record NoteRenameRequest(String from, String to, Long categoryId) {}
