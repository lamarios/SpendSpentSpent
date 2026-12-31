package com.ftpix.sss.services;

import static java.nio.file.Files.readAllBytes;
import static org.junit.jupiter.api.Assertions.*;

import com.ftpix.sss.TestConfig;
import com.ftpix.sss.TestContainerTest;
import com.ftpix.sss.controllers.api.ExpenseController;
import com.ftpix.sss.controllers.api.FileController;
import com.ftpix.sss.models.Expense;
import com.ftpix.sss.models.SSSFile;
import com.ftpix.sss.models.User;
import com.ftpix.sss.persistence.CategoryRepository;
import com.ftpix.sss.persistence.FilesRepository;
import com.ftpix.sss.utils.TestService;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;
import org.apache.commons.io.FileUtils;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.json.JsonMapper;

/**
 * A client must not be able to choose the name on disk or the owner of a file, nor attach files it
 * can't access to its expenses (GHSA-6jvv-jxrj-fh3m).
 */
@Import(TestConfig.class)
public class FileAccessSecurityTest extends TestContainerTest {

  // relative to the files folder (./files during tests), this is the project's pom.xml
  private static final String TRAVERSAL = "../pom.xml";

  @Autowired private ExpenseController expenseController;
  @Autowired private FileController fileController;
  @Autowired private FileService fileService;
  @Autowired private FilesRepository filesRepository;
  @Autowired private CategoryRepository categoryRepository;
  @Autowired private TestService testService;
  @Autowired private TransactionTemplate transactionTemplate;
  @Autowired private JsonMapper jsonMapper;

  @Value("${FILES_PATH:./files}")
  private String filePath;

  @Test
  public void createExpenseIgnoresClientFileNameAndOwner() throws Exception {
    // sanity check, the traversal target is really there
    assertTrue(Files.exists(Path.of(filePath).toRealPath().resolve(TRAVERSAL).normalize()));

    Expense created = expenseController.createOrUpdate(expenseFromApp(null, fileJson(null)));

    assertTrue(created.getFiles().isEmpty());
    assertNoFileNamed(TRAVERSAL);
  }

  @Test
  public void updateExpenseIgnoresClientFileNameAndOwner() throws Exception {
    Expense created = expenseController.createOrUpdate(expenseFromApp(null, ""));

    Expense updated =
        expenseController.createOrUpdate(expenseFromApp(created.getId(), fileJson(null)));

    assertTrue(updated.getFiles().isEmpty());
    assertNoFileNamed(TRAVERSAL);
  }

  @Test
  public void ownFileIsAttachedButItsNameCannotBeChanged() throws Exception {
    SSSFile upload = fileService.createFile(currentUser, testFile());
    String storedName = upload.getFileName();

    Expense created =
        expenseController.createOrUpdate(expenseFromApp(null, fileJson(upload.getId())));

    assertEquals(1, created.getFiles().size());
    assertEquals(upload.getId(), created.getFiles().getFirst().getId());

    transactionTemplate.executeWithoutResult(_ -> {
      SSSFile stored = filesRepository.findFirstById(upload.getId());
      assertEquals(storedName, stored.getFileName());
      assertEquals(currentUser.getId(), stored.getUser().getId());
      assertEquals(created.getId(), stored.getExpense().getId());
    });

    // and the same through an update
    Expense updated =
        expenseController.createOrUpdate(expenseFromApp(created.getId(), fileJson(upload.getId())));
    assertEquals(1, updated.getFiles().size());
    assertEquals(
        storedName,
        transactionTemplate.execute(
            _ -> filesRepository.findFirstById(upload.getId()).getFileName()));
  }

  @Test
  public void otherUsersFileCannotBeTakenOver() throws Exception {
    User other = testService.create(UUID.randomUUID() + "@test.com", false, "house");
    SSSFile othersFile = fileService.createFile(other, testFile());

    Expense created =
        expenseController.createOrUpdate(expenseFromApp(null, fileJson(othersFile.getId())));
    assertTrue(created.getFiles().isEmpty());

    Expense updated =
        expenseController.createOrUpdate(
            expenseFromApp(created.getId(), fileJson(othersFile.getId())));
    assertTrue(updated.getFiles().isEmpty());

    transactionTemplate.executeWithoutResult(_ -> {
      SSSFile stored = filesRepository.findFirstById(othersFile.getId());
      assertEquals(other.getId(), stored.getUser().getId());
      assertEquals(othersFile.getFileName(), stored.getFileName());
      assertNull(stored.getExpense());
    });

    assertEquals(
        404, fileController.downloadFile(othersFile.getId().toString()).getStatusCode().value());
  }

  @Test
  public void legacyFileOutsideFilesFolderIsNotServed() {
    // a record that was already in the db with a bad name
    UUID id = saveLegacyFile(TRAVERSAL);

    assertThrows(SecurityException.class, () -> fileController.downloadFile(id.toString()));
  }

  @Test
  public void legacyFileWithAbsolutePathIsNotServed() throws IOException {
    File outside = File.createTempFile("sss-outside", ".txt");
    outside.deleteOnExit();
    UUID id = saveLegacyFile(outside.getAbsolutePath());

    assertThrows(SecurityException.class, () -> fileController.downloadFile(id.toString()));
  }

  @Test
  public void legacyFileInsideFilesFolderIsStillServed() throws Exception {
    File testFile = loadTestFile();
    UUID id = saveLegacyFile("legacy-" + UUID.randomUUID() + ".png");
    String name = transactionTemplate.execute(_ -> filesRepository.findFirstById(id).getFileName());
    File legacy = new File(filePath, name);
    Files.copy(testFile.toPath(), legacy.toPath());

    try {
      var download = fileController.downloadFile(id.toString());
      assertArrayEquals(readAllBytes(testFile.toPath()), download.getBody());
    } finally {
      legacy.delete();
    }
  }

  @Test
  public void deleteDoesNotRemoveFilesOutsideFilesFolder() throws IOException {
    File outside = File.createTempFile("sss-outside", ".txt");
    outside.deleteOnExit();
    String relative =
        Path.of(filePath).toRealPath().relativize(outside.toPath().toRealPath()).toString();
    assertTrue(relative.startsWith(".."));

    for (String name : new String[] {relative, outside.getAbsolutePath()}) {
      UUID id = saveLegacyFile(name);
      transactionTemplate.executeWithoutResult(
          _ -> fileService.deleteFile(filesRepository.findFirstById(id)));

      assertTrue(outside.exists(), name);
      assertNull(filesRepository.findFirstById(id));
    }
  }

  private UUID saveLegacyFile(String fileName) {
    return transactionTemplate.execute(_ -> {
      SSSFile f = new SSSFile();
      f.setFileName(fileName);
      f.setUser(currentUser);
      f.setTimeCreated(System.currentTimeMillis());
      return filesRepository.save(f).getId();
    });
  }

  private void assertNoFileNamed(String fileName) {
    assertTrue(
        filesRepository.findAll().stream().noneMatch(f -> fileName.equals(f.getFileName())),
        "a file record named " + fileName + " was created");
  }

  /** A files entry as a malicious client would send it, with its own name and owner. */
  private String fileJson(UUID id) {
    return "{"
        + (id != null ? "\"id\":\"" + id + "\"," : "")
        + "\"fileName\":\""
        + TRAVERSAL
        + "\",\"user\":{\"id\":\""
        + currentUser.getId()
        + "\"}}";
  }

  /** Parses an expense the same way the API does with the request body. */
  private Expense expenseFromApp(Long id, String filesJson) {
    long categoryId = categoryRepository.findAllByUser(currentUser).getFirst().getId();
    String json =
        "{"
            + (id != null ? "\"id\":" + id + "," : "")
            + "\"amount\":1,\"date\":\"2025-01-01\",\"timestamp\":"
            + System.currentTimeMillis()
            + ",\"category\":{\"id\":"
            + categoryId
            + "},\"files\":["
            + filesJson
            + "]}";
    return jsonMapper.readValue(json, Expense.class);
  }

  private MockMultipartFile testFile() throws IOException {
    File f = loadTestFile();
    return new MockMultipartFile("test.png", "test.png", "image/png", readAllBytes(f.toPath()));
  }

  private File loadTestFile() throws IOException {
    try (InputStream in = FileUtils.class.getClassLoader().getResourceAsStream("test.png")) {
      assertNotNull(in);
      File temp = File.createTempFile("resource-", "-test.png");
      temp.deleteOnExit();
      Files.copy(in, temp.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
      return temp;
    }
  }
}
