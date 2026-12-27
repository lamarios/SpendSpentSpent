package com.ftpix.sss.models;

import com.ftpix.sss.utils.NoteSimilarity;
import java.util.List;

/**
 * Notes of a category written differently that likely mean the same thing. The first variant is the
 * suggested spelling to keep.
 */
public record SimilarNoteGroup(
    long categoryId, long total, List<NoteSimilarity.Variant> variants) {}
