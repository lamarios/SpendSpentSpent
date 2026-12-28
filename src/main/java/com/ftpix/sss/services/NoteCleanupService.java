package com.ftpix.sss.services;

import com.ftpix.sss.models.*;
import com.ftpix.sss.persistence.ExpenseRepository;
import com.ftpix.sss.persistence.NoteGroupDismissalRepository;
import com.ftpix.sss.utils.NoteSimilarity;
import java.sql.SQLException;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Helps users merge notes written differently that mean the same thing, or rename a note on every
 * expense using it. Only the user's own expenses are looked at and renamed, even on categories
 * shared within a household.
 */
@Service
public class NoteCleanupService {
  private final ExpenseRepository expenseRepository;
  private final NoteGroupDismissalRepository dismissalRepository;
  private final CategoryService categoryService;
  private final ExpenseService expenseService;
  private final HouseholdLocks householdLocks;

  public NoteCleanupService(
      ExpenseRepository expenseRepository,
      NoteGroupDismissalRepository dismissalRepository,
      CategoryService categoryService,
      ExpenseService expenseService,
      HouseholdLocks householdLocks) {
    this.expenseRepository = expenseRepository;
    this.dismissalRepository = dismissalRepository;
    this.categoryService = categoryService;
    this.expenseService = expenseService;
    this.householdLocks = householdLocks;
  }

  /**
   * The groups of similar notes, within each category, minus the ones the user said are not the
   * same.
   *
   * @param categoryId only this category, every category when null
   * @return the groups, the most used first
   */
  @Transactional(readOnly = true)
  public List<SimilarNoteGroup> findSimilar(User user, Long categoryId) {
    Map<Long, Map<String, Long>> usesPerCategory =
        expenseRepository.findOwnNotes(user).stream()
            .filter(n -> categoryId == null || n.categoryId() == categoryId)
            .map(n -> Map.entry(n.categoryId(), NoteSimilarity.body(n.note())))
            .filter(n -> !n.getValue().isBlank())
            .collect(
                Collectors.groupingBy(
                    Map.Entry::getKey,
                    Collectors.groupingBy(Map.Entry::getValue, Collectors.counting())));

    Map<Long, List<Set<String>>> dismissed =
        dismissalRepository.findByUser(user).stream()
            .collect(
                Collectors.groupingBy(
                    NoteGroupDismissal::getCategoryId,
                    Collectors.mapping(d -> Set.copyOf(d.getNotes()), Collectors.toList())));

    return usesPerCategory.entrySet().stream()
        .flatMap(
            category ->
                NoteSimilarity.group(category.getValue()).stream()
                    .filter(variants -> !isDismissed(variants, dismissed.get(category.getKey())))
                    .map(
                        variants ->
                            new SimilarNoteGroup(
                                category.getKey(),
                                variants.stream().mapToLong(NoteSimilarity.Variant::count).sum(),
                                variants)))
        .sorted(
            Comparator.comparingLong(SimilarNoteGroup::total)
                .reversed()
                .thenComparing(g -> g.variants().getFirst().note()))
        .toList();
  }

  /** A group stays dismissed until a spelling the user hasn't seen in it shows up. */
  private boolean isDismissed(List<NoteSimilarity.Variant> variants, List<Set<String>> dismissed) {
    if (dismissed == null) {
      return false;
    }
    Set<String> notes =
        variants.stream().map(NoteSimilarity.Variant::note).collect(Collectors.toSet());
    return dismissed.stream().anyMatch(d -> d.containsAll(notes));
  }

  /**
   * Renames the user's expenses of the category whose note body is one of the spellings to merge to
   * the new name, keeping their tags.
   */
  @Transactional
  public NoteMergeResult merge(User user, NoteMergeRequest request) throws SQLException {
    // the category might belong to a member leaving the household right now
    householdLocks.shared();
    Category category = categoryService.get(request.categoryId(), user);
    if (category == null) {
      throw new IllegalArgumentException("Unknown category");
    }
    String to = validTarget(request.to());
    if (request.from() == null || request.from().isEmpty()) {
      throw new IllegalArgumentException("No notes to merge");
    }

    Set<String> merged =
        request.from().stream()
            .filter(Objects::nonNull)
            .map(NoteSimilarity::body)
            .collect(Collectors.toCollection(HashSet::new));
    return rename(user, expenseRepository.findOwnWithNote(user, category), merged, to);
  }

  /**
   * The note bodies of the user's own expenses containing the query, ignoring case and accents: the
   * ones starting with it first, then the most used.
   *
   * @param query the text to look for, every note when blank
   * @param limit the most results to return
   */
  @Transactional(readOnly = true)
  public List<NoteSearchResult> search(User user, String query, int limit) {
    String plainQuery = query == null ? "" : NoteSimilarity.plain(query.trim());
    Map<String, Map<Long, Long>> uses =
        expenseRepository.findOwnNotes(user).stream()
            .map(n -> Map.entry(NoteSimilarity.body(n.note()), n.categoryId()))
            .filter(n -> !n.getKey().isBlank())
            .filter(n -> NoteSimilarity.plain(n.getKey()).contains(plainQuery))
            .collect(
                Collectors.groupingBy(
                    Map.Entry::getKey,
                    Collectors.groupingBy(Map.Entry::getValue, Collectors.counting())));

    return uses.entrySet().stream()
        .map(
            note -> {
              List<NoteSearchResult.CategoryUse> categories =
                  note.getValue().entrySet().stream()
                      .map(c -> new NoteSearchResult.CategoryUse(c.getKey(), c.getValue()))
                      .sorted(
                          Comparator.comparingLong(NoteSearchResult.CategoryUse::count)
                              .reversed()
                              .thenComparingLong(NoteSearchResult.CategoryUse::categoryId))
                      .toList();
              long total = categories.stream().mapToLong(NoteSearchResult.CategoryUse::count).sum();
              return new NoteSearchResult(note.getKey(), total, categories);
            })
        .sorted(
            Comparator.comparing((NoteSearchResult r) -> !startsWith(r.note(), plainQuery))
                .thenComparing(Comparator.comparingLong(NoteSearchResult::total).reversed())
                .thenComparing(NoteSearchResult::note))
        .limit(Math.max(limit, 0))
        .toList();
  }

  private static boolean startsWith(String note, String plainQuery) {
    return NoteSimilarity.plain(note).startsWith(plainQuery);
  }

  /**
   * Renames the user's own expenses whose note body is exactly from to the new name, in one
   * category or in all of them, keeping their tags and currency conversions.
   */
  @Transactional
  public NoteMergeResult rename(User user, NoteRenameRequest request) throws SQLException {
    // the category might belong to a member leaving the household right now
    householdLocks.shared();
    String to = validTarget(request.to());
    String from = NoteSimilarity.body(request.from());
    if (from.isBlank()) {
      throw new IllegalArgumentException("No note to rename");
    }

    List<Expense> expenses;
    if (request.categoryId() == null) {
      expenses = expenseRepository.findAllOwnWithNote(user);
    } else {
      Category category = categoryService.get(request.categoryId(), user);
      if (category == null) {
        throw new IllegalArgumentException("Unknown category");
      }
      expenses = expenseRepository.findOwnWithNote(user, category);
    }
    return rename(user, expenses, new HashSet<>(Set.of(from)), to);
  }

  /** The body of the new name of notes, refused when empty or with tags. */
  private static String validTarget(String note) {
    String to = NoteSimilarity.body(note);
    if (to.isBlank()) {
      throw new IllegalArgumentException("The new note can't be empty");
    }
    if (NoteSimilarity.TAG.matcher(note).find()) {
      throw new IllegalArgumentException("The new note can't contain tags");
    }
    return to;
  }

  /** Renames the expenses whose note body is one of from to to, keeping their tags. */
  private NoteMergeResult rename(User user, List<Expense> expenses, Set<String> from, String to) {
    // a note already reading the new name is left as it is, even if its spacing or the place of
    // its tags differs, so only the expenses the user was told about change
    from.remove(to);

    List<NoteChange> changes = new ArrayList<>();
    List<Expense> renamed = new ArrayList<>();
    for (Expense expense : expenses) {
      String note = expense.getNote();
      if (!from.contains(NoteSimilarity.body(note))) {
        continue;
      }
      changes.add(new NoteChange(expense.getId(), note));
      expense.setNote(NoteSimilarity.withBody(note, to));
      renamed.add(expense);
    }

    if (!renamed.isEmpty()) {
      expenseRepository.saveAll(renamed);
      expenseService.sendMessageToOtherUsers(user);
    }
    return new NoteMergeResult(changes.size(), changes);
  }

  /**
   * Puts back the notes a merge changed, on the user's own expenses.
   *
   * @return how many expenses got their note back
   */
  @Transactional
  public int undoMerge(User user, List<NoteChange> changes) {
    if (changes == null || changes.isEmpty()) {
      return 0;
    }
    Map<Long, String> previous =
        changes.stream().collect(Collectors.toMap(NoteChange::id, NoteChange::note, (a, _) -> a));
    List<Expense> expenses =
        expenseRepository.findOwnByIds(user, new ArrayList<>(previous.keySet()));
    expenses.forEach(e -> e.setNote(previous.get(e.getId())));
    if (!expenses.isEmpty()) {
      expenseRepository.saveAll(expenses);
      expenseService.sendMessageToOtherUsers(user);
    }
    return expenses.size();
  }

  /**
   * Remembers that the notes of a group are not the same, so the group isn't suggested again.
   *
   * @return the id of the dismissal, to undo it
   */
  @Transactional
  public long dismiss(User user, NoteDismissRequest request) throws SQLException {
    if (categoryService.get(request.categoryId(), user) == null) {
      throw new IllegalArgumentException("Unknown category");
    }
    List<String> notes =
        request.notes() == null
            ? List.of()
            : request.notes().stream()
                .filter(Objects::nonNull)
                .map(NoteSimilarity::body)
                .filter(n -> !n.isBlank())
                .distinct()
                .toList();
    if (notes.size() < 2) {
      throw new IllegalArgumentException("A group has at least two notes");
    }

    NoteGroupDismissal dismissal = new NoteGroupDismissal();
    dismissal.setUser(user);
    dismissal.setCategoryId(request.categoryId());
    dismissal.setNotes(new ArrayList<>(notes));
    return dismissalRepository.save(dismissal).getId();
  }

  /**
   * Suggests a dismissed group again.
   *
   * @return whether the user had such a dismissal
   */
  @Transactional
  public boolean undoDismiss(User user, long id) {
    return dismissalRepository.deleteByIdAndUser(id, user) > 0;
  }
}
