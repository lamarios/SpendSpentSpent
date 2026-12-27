package com.ftpix.sss.models;

import java.util.List;

/** Notes of a category, as a group of similar notes returned them, that are not the same. */
public record NoteDismissRequest(long categoryId, List<String> notes) {}
