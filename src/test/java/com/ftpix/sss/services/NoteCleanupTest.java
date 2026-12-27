package com.ftpix.sss.services;

import static org.junit.jupiter.api.Assertions.*;

import com.ftpix.sss.TestConfig;
import com.ftpix.sss.TestContainerTest;
import com.ftpix.sss.models.*;
import com.ftpix.sss.persistence.CategoryRepository;
import com.ftpix.sss.persistence.ExpenseRepository;
import com.ftpix.sss.persistence.UserRepository;
import com.ftpix.sss.utils.NoteSimilarity.Confidence;
import com.ftpix.sss.utils.NoteSimilarity.Variant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;

@Import(TestConfig.class)
public class NoteCleanupTest extends TestContainerTest {

  @Autowired private NoteCleanupService noteCleanupService;
  @Autowired private ExpenseService expenseService;
  @Autowired private HouseholdService householdService;
  @Autowired private CategoryRepository categoryRepository;
  @Autowired private ExpenseRepository expenseRepository;
  @Autowired private UserRepository userRepository;

  private Category category(String icon) {
    return categoryRepository.findAllByUser(currentUser).stream()
        .filter(c -> c.getIcon().equals(icon))
        .findFirst()
        .orElseThrow();
  }

  private Expense expense(User user, String icon, String note) throws Exception {
    Expense expense = new Expense();
    expense.setAmount(10);
    expense.setCategory(category(icon));
    expense.setDate(LocalDate.of(2026, 1, 15));
    expense.setTimestamp(
        expense.getDate().atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli());
    expense.setType(Expense.TYPE_NORMAL);
    expense.setNote(note);
    return expenseService.create(expense, user);
  }

  private Expense expense(String icon, String note) throws Exception {
    return expense(currentUser, icon, note);
  }

  private String noteOf(Expense expense) {
    return expenseRepository.findById(expense.getId()).orElseThrow().getNote();
  }

  @Test
  public void findsSimilarNotesWithinEachCategory() throws Exception {
    expense("house", "Groceries");
    expense("house", "Groceries");
    expense("house", "groceries #vacation");
    expense("house", "Rent");
    expense("cloth", "groceries");

    List<SimilarNoteGroup> groups = noteCleanupService.findSimilar(currentUser, null);

    assertEquals(1, groups.size());
    SimilarNoteGroup group = groups.get(0);
    assertEquals(category("house").getId(), group.categoryId());
    assertEquals(3, group.total());
    assertEquals(
        List.of(
            new Variant("Groceries", 2, Confidence.SURE),
            new Variant("groceries", 1, Confidence.SURE)),
        group.variants());

    assertEquals(List.of(), noteCleanupService.findSimilar(currentUser, category("cloth").getId()));
  }

  @Test
  public void mergeRenamesKeepingTagsAndCanBeUndone() throws Exception {
    Expense kept = expense("house", "Groceries");
    Expense spaced = expense("house", "Groceries  ");
    Expense lower = expense("house", "groceries #vacation");
    Expense converted = expense("house", "groceries\nUSD 12.34 -> MYR");
    Expense typo = expense("house", "Grocceries");
    Expense unticked = expense("house", "grocery");
    Expense otherCategory = expense("cloth", "groceries");

    NoteMergeResult result =
        noteCleanupService.merge(
            currentUser,
            new NoteMergeRequest(
                category("house").getId(), List.of("groceries", "Grocceries"), "Groceries"));

    assertEquals(3, result.renamed());
    assertEquals("Groceries", noteOf(kept));
    // already reading the new name
    assertEquals("Groceries  ", noteOf(spaced));
    assertEquals("Groceries #vacation", noteOf(lower));
    assertEquals("Groceries\nUSD 12.34 -> MYR", noteOf(converted));
    assertEquals("Groceries", noteOf(typo));
    assertEquals("grocery", noteOf(unticked));
    assertEquals("groceries", noteOf(otherCategory));

    assertEquals(3, noteCleanupService.undoMerge(currentUser, result.changes()));
    assertEquals("groceries\nUSD 12.34 -> MYR", noteOf(converted));
    assertEquals("groceries #vacation", noteOf(lower));
    assertEquals("Grocceries", noteOf(typo));
  }

  @Test
  public void mergeRejectsBadRequests() {
    long house = category("house").getId();
    assertThrows(
        IllegalArgumentException.class,
        () ->
            noteCleanupService.merge(currentUser, new NoteMergeRequest(house, List.of("a"), "  ")));
    assertThrows(
        IllegalArgumentException.class,
        () ->
            noteCleanupService.merge(
                currentUser, new NoteMergeRequest(house, List.of("a"), "Groceries #visa")));
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.merge(currentUser, new NoteMergeRequest(house, List.of(), "a")));
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.merge(currentUser, new NoteMergeRequest(-1, List.of("a"), "b")));
  }

  @Test
  public void dismissedGroupsComeBackOnlyWithANewSpelling() throws Exception {
    expense("house", "Coffee");
    expense("house", "coffee");
    long house = category("house").getId();

    long dismissal =
        noteCleanupService.dismiss(
            currentUser, new NoteDismissRequest(house, List.of("Coffee", "coffee")));
    assertEquals(List.of(), noteCleanupService.findSimilar(currentUser, null));

    assertTrue(noteCleanupService.undoDismiss(currentUser, dismissal));
    assertEquals(1, noteCleanupService.findSimilar(currentUser, null).size());
    noteCleanupService.dismiss(
        currentUser, new NoteDismissRequest(house, List.of("Coffee", "coffee")));

    expense("house", "Cofee");
    List<SimilarNoteGroup> groups = noteCleanupService.findSimilar(currentUser, null);
    assertEquals(1, groups.size());
    assertEquals(3, groups.get(0).variants().size());
  }

  @Test
  public void onlyTheUsersOwnExpensesAreLookedAtAndRenamed() throws Exception {
    User partner = new User();
    partner.setEmail("partner" + System.nanoTime() + "@test.com");
    partner.setFirstName("partner");
    partner.setLastName("test");
    partner = userRepository.save(partner);
    Household household = householdService.createHousehold(currentUser);
    householdService.inviteUser(currentUser, partner.getEmail());
    householdService.acceptInvitation(partner, household);

    expense("house", "Groceries");
    Expense partners = expense(partner, "house", "groceries");

    assertEquals(List.of(), noteCleanupService.findSimilar(currentUser, null));

    expense("house", "groceries");
    NoteMergeResult result =
        noteCleanupService.merge(
            currentUser,
            new NoteMergeRequest(category("house").getId(), List.of("groceries"), "Groceries"));

    assertEquals(1, result.renamed());
    assertEquals("groceries", noteOf(partners));
    // and a merge's changes can't be used to rename someone else's expense
    assertEquals(
        0,
        noteCleanupService.undoMerge(currentUser, List.of(new NoteChange(partners.getId(), "x"))));
    assertEquals("groceries", noteOf(partners));
  }
}
