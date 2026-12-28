package com.ftpix.sss.models;

import java.util.List;

/**
 * A note body used by the user's expenses, how many use it and in which categories, the most used
 * category first.
 */
public record NoteSearchResult(String note, long total, List<CategoryUse> categories) {
  /** How many of the user's expenses of a category use the note. */
  public record CategoryUse(long categoryId, long count) {}
}
