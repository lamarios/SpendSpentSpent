package com.ftpix.sss.persistence;

import com.ftpix.sss.models.NoteGroupDismissal;
import com.ftpix.sss.models.User;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface NoteGroupDismissalRepository extends JpaRepository<NoteGroupDismissal, Long> {
  List<NoteGroupDismissal> findByUser(User user);

  long deleteByIdAndUser(long id, User user);
}
