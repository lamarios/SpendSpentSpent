package com.ftpix.sss.utils;

import java.text.Normalizer;
import java.util.*;
import java.util.regex.MatchResult;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/**
 * Finds notes written differently that likely mean the same thing ("Groceries", "groceries",
 * "grocery", "Grocceries").
 *
 * <p>Notes are compared on their body: the note without its tags (#visa) or currency conversions
 * ("USD 12.34 -> MYR"), whitespace collapsed. Two bodies surely mean the same when, after removing
 * case, accents, punctuation and plurals, they have the same words in any order, or differ by a
 * typo. A body whose words contain all the words of another ("gas station" and "gas") is less
 * surely the same and is attached to the group of the shorter one.
 */
public final class NoteSimilarity {
  public static final Pattern TAG = Pattern.compile("#[\\p{L}\\p{M}\\p{N}_-]+");

  /**
   * A currency conversion the app adds to the note of an expense entered in another currency, e.g.
   * "USD 12.34 -> MYR".
   */
  public static final Pattern CONVERSION = Pattern.compile("\\p{Lu}{3} [\\d.,]+ -> \\p{Lu}{3}");

  private static final Pattern MARKS = Pattern.compile("\\p{M}+");
  private static final Pattern NON_WORD = Pattern.compile("[^\\p{L}\\p{N}]+");
  private static final Pattern SPACES = Pattern.compile("\\s+");

  public enum Confidence {
    SURE,
    LESS_SURE
  }

  /** A spelling of a note body, how many times it's used and how surely it's like the group's. */
  public record Variant(String note, long count, Confidence confidence) {}

  private NoteSimilarity() {}

  /** The note without its tags or currency conversions, whitespace collapsed and trimmed. */
  public static String body(String note) {
    if (note == null) {
      return "";
    }
    String withoutConversions = CONVERSION.matcher(note).replaceAll(" ");
    return SPACES.matcher(TAG.matcher(withoutConversions).replaceAll(" ")).replaceAll(" ").trim();
  }

  /** The tags of the note, in their order. */
  public static List<String> tags(String note) {
    return TAG.matcher(CONVERSION.matcher(note).replaceAll(" "))
        .results()
        .map(MatchResult::group)
        .toList();
  }

  /** The currency conversions of the note, in their order. */
  public static List<String> conversions(String note) {
    return CONVERSION.matcher(note).results().map(MatchResult::group).toList();
  }

  /**
   * The note with its body replaced, its tags kept after it and its currency conversions on their
   * own lines, as the app writes them.
   */
  public static String withBody(String note, String body) {
    List<String> tags = tags(note);
    StringBuilder result = new StringBuilder(body);
    if (!tags.isEmpty()) {
      result.append(' ').append(String.join(" ", tags));
    }
    conversions(note).forEach(c -> result.append('\n').append(c));
    return result.toString();
  }

  /**
   * Groups the bodies that are alike.
   *
   * @param uses each body and how many times it's used
   * @return the groups of at least two bodies, each starting with the spelling to keep (the most
   *     used of the sure ones), the others sorted by use; the groups sorted by total use
   */
  public static List<List<Variant>> group(Map<String, Long> uses) {
    List<Body> bodies =
        uses.entrySet().stream()
            .filter(e -> !e.getKey().isBlank())
            .map(e -> new Body(e.getKey(), e.getValue(), words(e.getKey())))
            .filter(b -> !b.words().isEmpty())
            // stable order, so ties resolve the same way every time
            .sorted(Comparator.comparing(Body::note))
            .toList();

    // bodies surely alike
    int[] sure = new int[bodies.size()];
    Arrays.setAll(sure, i -> i);
    for (int i = 0; i < bodies.size(); i++) {
      for (int j = i + 1; j < bodies.size(); j++) {
        if (surelyAlike(bodies.get(i), bodies.get(j))) {
          union(sure, i, j);
        }
      }
    }

    Map<Integer, List<Body>> byCluster = new LinkedHashMap<>();
    for (int i = 0; i < bodies.size(); i++) {
      byCluster.computeIfAbsent(find(sure, i), _ -> new ArrayList<>()).add(bodies.get(i));
    }
    List<Cluster> clusters = byCluster.values().stream().map(Cluster::new).toList();

    // a cluster is attached to the most used cluster whose words are a part of its own, a forest
    // as the parent always has fewer words
    Map<Cluster, Cluster> parent = new HashMap<>();
    for (Cluster cluster : clusters) {
      clusters.stream()
          .filter(other -> other != cluster && cluster.contains(other))
          .max(
              Comparator.comparingLong(Cluster::uses)
                  .thenComparing(c -> -c.words().size())
                  .thenComparing(c -> c.main().note(), Comparator.reverseOrder()))
          .ifPresent(p -> parent.put(cluster, p));
    }

    Map<Cluster, List<Cluster>> groups = new LinkedHashMap<>();
    for (Cluster cluster : clusters) {
      Cluster root = cluster;
      while (parent.containsKey(root)) {
        root = parent.get(root);
      }
      groups.computeIfAbsent(root, _ -> new ArrayList<>()).add(cluster);
    }

    Comparator<Body> byUse =
        Comparator.comparingLong(Body::count).reversed().thenComparing(Body::note);

    return groups.entrySet().stream()
        .map(
            group -> {
              Cluster root = group.getKey();
              Body keep = root.main();
              List<Variant> variants = new ArrayList<>();
              variants.add(new Variant(keep.note(), keep.count(), Confidence.SURE));
              group.getValue().stream()
                  .flatMap(c -> c.bodies().stream().map(b -> Map.entry(b, c == root)))
                  .filter(e -> e.getKey() != keep)
                  .sorted(Map.Entry.comparingByKey(byUse))
                  .forEach(
                      e ->
                          variants.add(
                              new Variant(
                                  e.getKey().note(),
                                  e.getKey().count(),
                                  e.getValue() ? Confidence.SURE : Confidence.LESS_SURE)));
              return variants;
            })
        .filter(variants -> variants.size() > 1)
        .sorted(
            Comparator.comparingLong(
                    (List<Variant> variants) -> variants.stream().mapToLong(Variant::count).sum())
                .reversed()
                .thenComparing(variants -> variants.getFirst().note()))
        .toList();
  }

  /** The text lower case and without accents, to compare it loosely. */
  public static String plain(String text) {
    return MARKS
        .matcher(Normalizer.normalize(text, Normalizer.Form.NFD))
        .replaceAll("")
        .toLowerCase(Locale.ROOT);
  }

  /** The words of a body, lower case, without accents, punctuation or plural. */
  static List<String> words(String body) {
    return Arrays.stream(NON_WORD.split(plain(body)))
        .filter(w -> !w.isEmpty())
        .map(NoteSimilarity::singular)
        .toList();
  }

  /** A naive English singular, good enough to compare notes. */
  static String singular(String word) {
    if (word.length() <= 3 || !word.endsWith("s") || word.endsWith("ss")) {
      return word;
    }
    if (word.endsWith("ies")) {
      return word.substring(0, word.length() - 3) + "y";
    }
    if (word.endsWith("ches")
        || word.endsWith("shes")
        || word.endsWith("xes")
        || word.endsWith("sses")) {
      return word.substring(0, word.length() - 2);
    }
    return word.substring(0, word.length() - 1);
  }

  private static boolean surelyAlike(Body a, Body b) {
    if (a.key().equals(b.key())) {
      return true;
    }
    // a typo: same first letter, as typos rarely are on it ("Lunch" and "Bunch" aren't alike), and
    // long enough not to confuse short words
    String x = a.key(), y = b.key();
    int longest = Math.max(x.length(), y.length());
    if (longest < 6 || x.charAt(0) != y.charAt(0)) {
      return false;
    }
    int allowed = longest >= 10 ? 2 : 1;
    return Math.abs(x.length() - y.length()) <= allowed && distance(x, y, allowed) <= allowed;
  }

  /** Levenshtein distance, stopping once it's over the limit. */
  static int distance(String a, String b, int limit) {
    int[] previous = new int[b.length() + 1];
    int[] current = new int[b.length() + 1];
    for (int j = 0; j <= b.length(); j++) {
      previous[j] = j;
    }
    for (int i = 1; i <= a.length(); i++) {
      current[0] = i;
      int rowMin = current[0];
      for (int j = 1; j <= b.length(); j++) {
        int cost = a.charAt(i - 1) == b.charAt(j - 1) ? 0 : 1;
        current[j] =
            Math.min(Math.min(current[j - 1] + 1, previous[j] + 1), previous[j - 1] + cost);
        rowMin = Math.min(rowMin, current[j]);
      }
      if (rowMin > limit) {
        return rowMin;
      }
      int[] swap = previous;
      previous = current;
      current = swap;
    }
    return previous[b.length()];
  }

  private static int find(int[] parent, int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  private static void union(int[] parent, int a, int b) {
    int ra = find(parent, a), rb = find(parent, b);
    if (ra != rb) {
      parent[Math.max(ra, rb)] = Math.min(ra, rb);
    }
  }

  private record Body(String note, long count, List<String> words) {
    /** The words in any order. */
    String key() {
      return words.stream().sorted().collect(Collectors.joining(" "));
    }
  }

  private static final class Cluster {
    private final List<Body> bodies;
    private final Body main;
    private final Set<String> words;
    private final long uses;

    Cluster(List<Body> bodies) {
      this.bodies = bodies;
      this.main =
          bodies.stream()
              .max(
                  Comparator.comparingLong(Body::count)
                      .thenComparing(Body::note, Comparator.reverseOrder()))
              .orElseThrow();
      this.words = new HashSet<>(main.words());
      this.uses = bodies.stream().mapToLong(Body::count).sum();
    }

    List<Body> bodies() {
      return bodies;
    }

    Body main() {
      return main;
    }

    Set<String> words() {
      return words;
    }

    long uses() {
      return uses;
    }

    /**
     * Whether the other cluster's words are a strict part of this one's, ignoring words too short
     * to mean anything alone.
     */
    boolean contains(Cluster other) {
      return other.words.size() < words.size()
          && other.words.stream().anyMatch(w -> w.length() >= 3)
          && words.containsAll(other.words);
    }
  }
}
