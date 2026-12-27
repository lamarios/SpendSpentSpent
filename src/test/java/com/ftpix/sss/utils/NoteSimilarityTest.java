package com.ftpix.sss.utils;

import static org.junit.jupiter.api.Assertions.*;

import com.ftpix.sss.utils.NoteSimilarity.Confidence;
import com.ftpix.sss.utils.NoteSimilarity.Variant;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

public class NoteSimilarityTest {

  private static List<String> notes(List<Variant> group) {
    return group.stream().map(Variant::note).toList();
  }

  @Test
  public void groupsCaseTyposAndPlurals() {
    var groups =
        NoteSimilarity.group(
            Map.of("Groceries", 41L, "groceries", 23L, "grocery", 6L, "Grocceries", 2L));

    assertEquals(1, groups.size());
    assertEquals(List.of("Groceries", "groceries", "grocery", "Grocceries"), notes(groups.get(0)));
    assertTrue(groups.get(0).stream().allMatch(v -> v.confidence() == Confidence.SURE));
  }

  @Test
  public void groupsWordOrderPunctuationAndAccents() {
    var groups =
        NoteSimilarity.group(
            Map.of(
                "Lunch work", 12L, "Work lunch", 9L, "lunch @ work", 5L, "Café", 3L, "cafe", 1L));

    assertEquals(2, groups.size());
    assertEquals(List.of("Lunch work", "Work lunch", "lunch @ work"), notes(groups.get(0)));
    assertEquals(List.of("Café", "cafe"), notes(groups.get(1)));
  }

  @Test
  public void notesContainingAnotherAreLessSure() {
    var groups =
        NoteSimilarity.group(
            Map.of("Netflix", 12L, "netflix sub", 4L, "Netflix subscription", 3L, "Gas", 20L));

    assertEquals(1, groups.size());
    var group = groups.get(0);
    assertEquals(List.of("Netflix", "netflix sub", "Netflix subscription"), notes(group));
    assertEquals(Confidence.SURE, group.get(0).confidence());
    assertEquals(Confidence.LESS_SURE, group.get(1).confidence());
    assertEquals(Confidence.LESS_SURE, group.get(2).confidence());
  }

  @Test
  public void keepsTheMostUsedSureSpellingEvenWhenALessSureOneIsUsedMore() {
    var groups = NoteSimilarity.group(Map.of("gas", 2L, "Gas", 3L, "Gas station", 10L));

    assertEquals(
        List.of(
            new Variant("Gas", 3, Confidence.SURE),
            new Variant("Gas station", 10, Confidence.LESS_SURE),
            new Variant("gas", 2, Confidence.SURE)),
        groups.get(0));
  }

  @Test
  public void doesNotGroupDifferentShortWordsOrOtherFirstLetters() {
    assertEquals(
        List.of(),
        NoteSimilarity.group(Map.of("Rent", 1L, "Tent", 1L, "Lunch", 1L, "Bunch", 1L, "Bus", 1L)));
    assertEquals(List.of(), NoteSimilarity.group(Map.of("Coffee", 1L, "Toffee", 1L)));
  }

  @Test
  public void aNoteDoesNotChainTwoUnrelatedNotes() {
    var groups = NoteSimilarity.group(Map.of("Coffee", 10L, "Coffee with Tom", 1L, "Tom", 2L));

    assertEquals(1, groups.size());
    assertEquals(List.of("Coffee", "Coffee with Tom"), notes(groups.get(0)));
  }

  @Test
  public void currencyConversionsAreLeftOutAndKept() {
    assertEquals("Lunch", NoteSimilarity.body("Lunch #visa\nUSD 12.34 -> MYR"));
    assertEquals("lunch", NoteSimilarity.body("lunch\nUSD 12.34 -> MYR"));
    assertEquals("", NoteSimilarity.body("EUR 1,200.00 -> MYR"));
    assertEquals(List.of("#visa"), NoteSimilarity.tags("Lunch #visa\nUSD 12.34 -> MYR"));
    assertEquals(
        "Lunch #visa\nUSD 12.34 -> MYR",
        NoteSimilarity.withBody("lunch #visa\nUSD 12.34 -> MYR", "Lunch"));
    assertEquals(
        "Groceries\nEUR 5.00 -> MYR",
        NoteSimilarity.withBody("grocery\nEUR 5.00 -> MYR", "Groceries"));
  }

  @Test
  public void bodiesIgnoreTagsAndSpacing() {
    assertEquals("Groceries", NoteSimilarity.body("  Groceries   #vacation "));
    assertEquals("Lunch work", NoteSimilarity.body("Lunch  #visa work"));
    assertEquals("", NoteSimilarity.body("#visa"));
    assertEquals(
        "Groceries #vacation #visa",
        NoteSimilarity.withBody("#vacation groceries #visa", "Groceries"));
    assertEquals("Groceries", NoteSimilarity.withBody("grocery", "Groceries"));
  }
}
