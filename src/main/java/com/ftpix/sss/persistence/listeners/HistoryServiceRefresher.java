package com.ftpix.sss.persistence.listeners;

import com.ftpix.sss.services.HistoryService;
import jakarta.persistence.PostPersist;
import jakarta.persistence.PostRemove;
import jakarta.persistence.PostUpdate;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.Ordered;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Component
public class HistoryServiceRefresher {
  private static final Logger logger = LogManager.getLogger();

  private static HistoryService historyService;

  // Lazy: Hibernate creates this listener while building the EntityManagerFactory, which
  // HistoryService's repositories depend on, so resolving it eagerly is a circular dependency.
  @Autowired
  public void setHistoryService(@Lazy HistoryService historyService) {
    HistoryServiceRefresher.historyService = historyService;
  }

  @PostPersist
  @PostUpdate
  @PostRemove
  public void onChanged(Object entity) {
    // one refresh per transaction is enough, no matter how many entities changed
    boolean alreadyScheduled =
        TransactionSynchronizationManager.getSynchronizations().stream()
            .anyMatch(RefreshAfterCommit.class::isInstance);
    if (!alreadyScheduled) {
      TransactionSynchronizationManager.registerSynchronization(new RefreshAfterCommit());
    }
  }

  private static class RefreshAfterCommit implements TransactionSynchronization {
    @Override
    public void afterCommit() {
      // the change is committed, failing here would make it look like it failed
      try {
        historyService.refreshMaterializedViews();
      } catch (RuntimeException e) {
        logger.error("Error refreshing the history views", e);
      }
    }

    @Override
    public int getOrder() {
      // before the clients are told to reload, see AfterCommitMessages
      return Ordered.HIGHEST_PRECEDENCE;
    }
  }
}
