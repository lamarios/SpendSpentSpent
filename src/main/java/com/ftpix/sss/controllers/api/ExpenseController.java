package com.ftpix.sss.controllers.api;

import static com.ftpix.sss.Constants.TIMEZONE_HEADER;

import com.ftpix.sss.models.*;
import com.ftpix.sss.services.ExpenseService;
import com.ftpix.sss.services.NoteCleanupService;
import com.ftpix.sss.services.UserService;
import com.ftpix.sss.utils.CategoryPredictor;
import com.ftpix.sss.utils.DateUtils;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.sql.SQLException;
import java.text.ParseException;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutionException;
import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.properties.bind.DefaultValue;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/API/Expense")
@Tag(name = "Expenses")
@SecurityRequirement(name = "bearerAuth")
public class ExpenseController {
  public static final String DATE = "date";
  protected final Log logger = LogFactory.getLog(this.getClass());
  private final UserService userService;
  private final ExpenseService expenseService;
  private final NoteCleanupService noteCleanupService;
  private final ZoneId zoneId;

  @Autowired
  public ExpenseController(
      UserService userService,
      ExpenseService expenseService,
      NoteCleanupService noteCleanupService,
      ZoneId zoneId) {
    this.userService = userService;
    this.expenseService = expenseService;
    this.noteCleanupService = noteCleanupService;
    this.zoneId = zoneId;
  }

  /**
   * Gets all expenses
   *
   * @return the list of expenses
   * @throws SQLException
   */
  @GetMapping
  public List<Expense> getAll() throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.getAll(currentUser);
  }

  /**
   * GEts a single Expense
   *
   * @param id the id of the expense to get
   * @return the Expense
   * @throws SQLException
   */
  @GetMapping(value = "/ById/{id}")
  public Expense get(@PathVariable("id") long id) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.get(id, currentUser);
  }

  /**
   * Gets the expenses in dending on dates given as parameter
   *
   * @param month yyyy-mm if only requesting for a specific month
   * @return
   * @throws SQLException
   * @throws ParseException
   */
  @GetMapping(value = "/ByDay")
  @Operation(description = "Gets the expenses of a given month day by day")
  public Map<String, DailyExpense> getByDay(
      @Parameter(description = "Given month, format yyyy-mm ex: 2020-03") @RequestParam
          String month,
      @RequestHeader(value = TIMEZONE_HEADER, defaultValue = "") String zoneId)
      throws Exception {
    final User currentUser = userService.getCurrentUser();

    Map<String, DailyExpense> byDay =
        expenseService.getByDay(month, currentUser, DateUtils.parseZoneId(zoneId, this.zoneId));
    return byDay;
  }

  /**
   * Get the list of months where expenses are available
   *
   * @return
   */
  @GetMapping("/GetMonths")
  public List<String> getMonths(
      @RequestHeader(value = TIMEZONE_HEADER, defaultValue = "") String zone) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.getMonths(currentUser, DateUtils.parseZoneId(zone, zoneId));
  }

  /**
   * create an Expense
   *
   * @return the expense
   * @throws SQLException
   */
  @PostMapping
  public Expense createOrUpdate(@RequestBody Expense expense) throws Exception {
    final User currentUser = userService.getCurrentUser();
    if (expense.getId() != null) {
      return expenseService.update(expense, currentUser);
    } else {
      return expenseService.create(expense, currentUser);
    }
  }

  /**
   * Deletes an expense by its ID
   *
   * @param id the id of the expense to delete
   * @return true if it went well
   * @throws SQLException
   */
  @DeleteMapping("/{id}")
  public boolean delete(@PathVariable("id") long id) throws Exception {
    final User currentUser = userService.getCurrentUser();
    Expense expense = get(id);
    boolean delete = expenseService.delete(id, currentUser);
    return delete;
  }

  @PostMapping("/suggest-notes")
  public Map<String, Long> suggestNotes(@RequestBody Expense expense) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.suggestNotes(currentUser, expense);
  }

  @PostMapping("/suggest-notes-ranked")
  public List<String> suggestNotesRanked(@RequestBody Expense expense) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.suggestNotesRanked(currentUser, expense);
  }

  @PostMapping("/notes-autocomplete")
  public Map<String, Long> noteAutoComplete(@RequestBody String text) throws SQLException {
    if (text.isBlank()) {
      return new HashMap<>();
    }

    final User currentUser = userService.getCurrentUser();
    return expenseService.autoCompleteNote(currentUser, text);
  }

  @GetMapping("/notes/similar")
  @Operation(
      description =
          "Groups of the user's notes written differently that likely mean the same thing, within each category. The first variant of a group is the suggested spelling to keep.")
  public List<SimilarNoteGroup> similarNotes(
      @Parameter(description = "Only this category") @RequestParam(required = false)
          Long category) {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.findSimilar(currentUser, category);
  }

  @PostMapping("/notes/merge")
  @Operation(
      description =
          "Renames the user's expenses of the category whose note (without its tags) is one of from to to, keeping tags. Returns the previous notes to undo it.")
  public NoteMergeResult mergeNotes(@RequestBody NoteMergeRequest request) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.merge(currentUser, request);
  }

  @GetMapping("/notes/search")
  @Operation(
      description =
          "The notes (without their tags or currency conversions) of the user's expenses containing the query, ignoring case and accents, with how many expenses use them in each category")
  public List<NoteSearchResult> searchNotes(
      @Parameter(description = "Text to look for, every note when empty")
          @RequestParam(required = false, defaultValue = "")
          String query,
      @Parameter(description = "Most results to return") @RequestParam(defaultValue = "50")
          int limit) {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.search(currentUser, query, Math.min(limit, 200));
  }

  @PostMapping("/notes/rename")
  @Operation(
      description =
          "Renames the user's expenses whose note (without its tags) is exactly from to to, in one category or all of them when categoryId is empty, keeping tags and currency conversions. Returns the previous notes to undo it with /notes/merge/undo.")
  public NoteMergeResult renameNote(@RequestBody NoteRenameRequest request) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.rename(currentUser, request);
  }

  @PostMapping("/notes/merge/undo")
  @Operation(description = "Puts back the notes a merge changed, as the merge returned them")
  public int undoMergeNotes(@RequestBody List<NoteChange> changes) {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.undoMerge(currentUser, changes);
  }

  @PostMapping("/notes/dismiss")
  @Operation(
      description =
          "Remembers that the notes of a group are not the same, so it isn't suggested again")
  public long dismissNotes(@RequestBody NoteDismissRequest request) throws Exception {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.dismiss(currentUser, request);
  }

  @DeleteMapping("/notes/dismiss/{id}")
  @Operation(description = "Suggests a dismissed group of notes again")
  public boolean undoDismissNotes(@PathVariable("id") long id) {
    final User currentUser = userService.getCurrentUser();
    return noteCleanupService.undoDismiss(currentUser, id);
  }

  @GetMapping("/limits")
  public ExpenseLimits getExpenseLimits() throws Exception {
    final User currentUser = userService.getCurrentUser();
    return expenseService.getLimits(currentUser);
  }

  @GetMapping("/diff/{current-day}")
  public double getDiffWithPreviousPeriod(
      @PathVariable("current-day") String currentDay,
      @RequestParam(value = "include-recurring", defaultValue = "true") boolean includeRecurring,
      @DefaultValue("") @RequestHeader(TIMEZONE_HEADER) String timeZone)
      throws SQLException {

    var currentUser = userService.getCurrentUser();
    return expenseService.diffWithPreviousPeriod(
        currentUser, currentDay, includeRecurring, DateUtils.parseZoneId(timeZone, this.zoneId));
  }

  @GetMapping("/suggest")
  public List<CategoryPredictor.CategoryPrediction> suggestCategory(
      @RequestHeader(value = TIMEZONE_HEADER, defaultValue = "") String timeZone,
      @RequestParam(value = "latitude", required = false) Double latitude,
      @RequestParam(value = "longitude", required = false) Double longitude)
      throws SQLException, ExecutionException, InterruptedException {
    var currentUser = userService.getCurrentUser();
    return expenseService.getExpenseCategorySuggestion(
        currentUser, DateUtils.parseZoneId(timeZone, zoneId), latitude, longitude);
  }
}
