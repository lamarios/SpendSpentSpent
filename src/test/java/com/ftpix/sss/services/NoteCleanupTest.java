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

  @Test
  public void searchFindsNoteBodiesIgnoringCaseAndAccents() throws Exception {
    long house = category("house").getId();
    long cloth = category("cloth").getId();
    expense("house", "Café #work");
    expense("house", "Cafe\nUSD 4.50 -> MYR");
    expense("cloth", "Café");
    expense("house", "Iced cafe");
    expense("house", "Iced cafe");
    expense("house", "Rent");

    List<NoteSearchResult> results = noteCleanupService.search(currentUser, "CAFE", 50);

    assertEquals(
        List.of(
            // starting with the query comes first, then the most used
            new NoteSearchResult(
                "Café",
                2,
                List.of(
                    new NoteSearchResult.CategoryUse(Math.min(house, cloth), 1),
                    new NoteSearchResult.CategoryUse(Math.max(house, cloth), 1))),
            new NoteSearchResult("Cafe", 1, List.of(new NoteSearchResult.CategoryUse(house, 1))),
            new NoteSearchResult(
                "Iced cafe", 2, List.of(new NoteSearchResult.CategoryUse(house, 2)))),
        results);
    assertEquals(4, noteCleanupService.search(currentUser, "", 50).size());
    assertEquals(1, noteCleanupService.search(currentUser, "", 1).size());
  }

  @Test
  public void renameAppliesToEveryMatchingExpenseKeepingTagsAndConversions() throws Exception {
    Expense plain = expense("house", "Lunch");
    Expense tagged = expense("house", "Lunch #work #team");
    Expense converted = expense("house", "Lunch #work\nUSD 12.34 -> MYR");
    Expense otherCategory = expense("cloth", "Lunch");
    Expense otherCase = expense("house", "lunch");
    Expense longer = expense("house", "Lunch with Bob");

    NoteMergeResult result =
        noteCleanupService.rename(currentUser, new NoteRenameRequest("Lunch", "Team lunch", null));

    assertEquals(4, result.renamed());
    assertEquals("Team lunch", noteOf(plain));
    assertEquals("Team lunch #work #team", noteOf(tagged));
    assertEquals("Team lunch #work\nUSD 12.34 -> MYR", noteOf(converted));
    assertEquals("Team lunch", noteOf(otherCategory));
    // only the exact note is renamed
    assertEquals("lunch", noteOf(otherCase));
    assertEquals("Lunch with Bob", noteOf(longer));

    assertEquals(4, noteCleanupService.undoMerge(currentUser, result.changes()));
    assertEquals("Lunch #work\nUSD 12.34 -> MYR", noteOf(converted));
    assertEquals("Lunch", noteOf(otherCategory));

    // in one category only
    result =
        noteCleanupService.rename(
            currentUser, new NoteRenameRequest("Lunch", "Meal", category("cloth").getId()));
    assertEquals(1, result.renamed());
    assertEquals("Meal", noteOf(otherCategory));
    assertEquals("Lunch", noteOf(plain));
  }

  @Test
  public void renameOnlyTouchesTheUsersOwnExpenses() throws Exception {
    User partner = new User();
    partner.setEmail("partner" + System.nanoTime() + "@test.com");
    partner.setFirstName("partner");
    partner.setLastName("test");
    partner = userRepository.save(partner);
    Household household = householdService.createHousehold(currentUser);
    householdService.inviteUser(currentUser, partner.getEmail());
    householdService.acceptInvitation(partner, household);

    Expense mine = expense("house", "Groceries");
    Expense partners = expense(partner, "house", "Groceries");

    assertEquals(1, noteCleanupService.search(currentUser, "groc", 50).getFirst().total());
    NoteMergeResult result =
        noteCleanupService.rename(currentUser, new NoteRenameRequest("Groceries", "Food", null));

    assertEquals(1, result.renamed());
    assertEquals("Food", noteOf(mine));
    assertEquals("Groceries", noteOf(partners));
  }

  @Test
  public void renameRejectsBadRequests() {
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.rename(currentUser, new NoteRenameRequest("a", " ", null)));
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.rename(currentUser, new NoteRenameRequest("a", "b #visa", null)));
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.rename(currentUser, new NoteRenameRequest("#visa", "b", null)));
    assertThrows(
        IllegalArgumentException.class,
        () -> noteCleanupService.rename(currentUser, new NoteRenameRequest("a", "b", -1L)));
  }
}
