package com.ftpix.sss.controllers;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.ftpix.sss.Constants;
import com.ftpix.sss.models.CurrencyStatus;
import com.ftpix.sss.models.Settings;
import com.ftpix.sss.persistence.UserRepository;
import com.ftpix.sss.services.*;
import com.ftpix.sss.utils.Version;
import freemarker.template.Configuration;
import freemarker.template.Template;
import freemarker.template.TemplateException;
import java.io.IOException;
import java.io.StringWriter;
import java.security.InvalidParameterException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.info.BuildProperties;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@Controller
public class ApplicationController {
  private static final Logger logger = LogManager.getLogger();

  private final EmailService emailService;

  private final SettingsService settingsService;

  private final Configuration templateEngine;
  private final BuildProperties buildProperties;
  private final CurrencyService currencyService;
  private final DataExportImportService dataExportImportService;
  private final UserRepository userRepository;

  public static final Version MIN_APP_VERSION = new Version(2, 14, 0);

  private final OIDCService oidcService;

  @Autowired
  public ApplicationController(
      EmailService emailService,
      SettingsService settingsService,
      Configuration templateEngine,
      BuildProperties buildProperties,
      CurrencyService currencyService,
      DataExportImportService dataExportImportService,
      UserRepository userRepository,
      OIDCService oidcService) {
    this.emailService = emailService;
    this.settingsService = settingsService;

    this.templateEngine = templateEngine;
    this.buildProperties = buildProperties;
    this.currencyService = currencyService;
    this.dataExportImportService = dataExportImportService;
    this.userRepository = userRepository;
    this.oidcService = oidcService;
  }

  @PostMapping("/import")
  @ResponseStatus(code = HttpStatus.OK, reason = "OK")
  @Transactional
  public void importData(
      @RequestParam("file") MultipartFile file,
      @RequestHeader("Authorization") String importPassword)
      throws IOException {
    try {
      logger.info(
          "Received file for import name: {},  {} bytes",
          file.getOriginalFilename(),
          file.getSize());
      dataExportImportService.importData(file, importPassword);
    } catch (Exception e) {
      logger.error("Failed to import data", e);
      throw e;
    }
  }

  /**
   * Returns few values that will be use by the login screen so it knows what to display
   *
   * @return the configuration values, by name
   */
  @GetMapping(
      value = "/config",
      produces = {MediaType.APPLICATION_JSON_VALUE})
  @ResponseBody
  @Transactional
  public Map<String, Object> getConfig() throws SQLException, JsonProcessingException {

    Map<String, Object> results = new HashMap<>();

    StringBuilder sb = new StringBuilder();

    Optional<String> motd =
        Optional.ofNullable(settingsService.getByName(Settings.MOTD)).map(Settings::getValue);

    if (motd.isEmpty()) {
      motd = Constants.ANNOUNCEMENT_MESSAGE;
    }

    motd.ifPresent(sb::append);

    long userCount = userRepository.count();

    if (userCount == 0) {
      if (!sb.isEmpty()) {
        sb.append("\n\n");
      }
      sb.append(
          "There are no users on this instance, the first user to sign up will be set as an admin. If the signup link doesn't show up, add the environment variable ALLOW_SIGNUP=1.\n\nIf you had existing expenses from a previous version it will be all migrated to the first user to sign up.");
    }

    final boolean allowSignups =
        Optional.ofNullable(settingsService.getByName(Settings.ALLOW_SIGNUP))
            .map(Settings::getValue)
            .map(v -> v.equalsIgnoreCase("1"))
            .orElse(Constants.ALLOW_SIGNUP);

    results.put("hasSubscription", Constants.HAS_SUBSCRIPTIONS);

    results.put("announcement", sb.toString());

    results.put("allowSignup", allowSignups);

    // without SMTP the reset link is printed in the server logs instead of emailed
    results.put("canResetPassword", true);
    results.put("resetPasswordViaLogs", !emailService.isEnabled());

    results.put("backendVersion", buildProperties.getVersion());
    results.put("minAppVersion", MIN_APP_VERSION.toString());

    results.put("canConvertCurrency", currencyService.canUseCurrencyConversion());

    // clients only offer a first occurrence when creating a recurring expense if the server says
    // it takes it into account
    results.put("canChooseRecurringFirstOccurrence", true);

    // clients only offer to change the schedule of a recurring expense if the server moves its
    // next occurrence along
    results.put("canEditRecurringSchedule", true);

    if (oidcService.getOidcDiscoveryUrl() != null) {
      results.put("oidc", oidcService.getOidcConfig());
    }

    CurrencyStatus currencyStatus = currencyService.getQuota();
    if (currencyStatus != null) {
      results.put(
          "convertCurrencyQuota", currencyStatus.getRemaining() + "/" + currencyStatus.getTotal());
    } else {
      results.put("convertCurrencyQuota", "");
    }

    results.put(
        "demoMode",
        Optional.ofNullable(settingsService.getByName(Settings.DEMO_MODE))
            .map(s -> s.getValue().equalsIgnoreCase("1"))
            .orElse(false));

    return results;
  }

  @RequestMapping("/signup-screen")
  public String serveSignUp() {
    return serveIndex();
  }

  @RequestMapping(value = "/")
  public String serveIndex() {
    // index.html is the Flutter web app, served from the static resources at runtime
    //noinspection SpringMVCViewInspection
    return "index.html";
  }

  @GetMapping(value = "/reset-password", produces = MediaType.TEXT_HTML_VALUE)
  @ResponseBody
  public String resetPassword(@RequestParam("reset-id") String resetId)
      throws IOException, TemplateException {
    if (resetId == null) {
      throw new InvalidParameterException("Invalid request");
    }

    try (StringWriter templateStr = new StringWriter()) {

      Map<String, Object> templateData = new HashMap<>();
      templateData.put("resetId", resetId);
      final Template template = templateEngine.getTemplate("web/reset-password.ftl");
      template.process(templateData, templateStr);

      return templateStr.toString();
    }
  }

  @RequestMapping(value = "/history")
  public String serveHistory() {
    return serveIndex();
  }

  @RequestMapping(value = "/login-screen")
  public String servceLogin() {
    return serveIndex();
  }

  @RequestMapping(value = "/settings")
  public String serveSettings() {
    return serveIndex();
  }

  @RequestMapping(value = "/graphs")
  public String serveGraphs() {
    return serveIndex();
  }

  @RequestMapping(value = "/edit-profile")
  public String editProfile() {
    return serveIndex();
  }
}
