package com.ftpix.sss.models;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** A group of similar notes the user said are not the same. */
@Entity
@Table(name = "note_group_dismissal")
public class NoteGroupDismissal {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne
  @JoinColumn(name = "user_id")
  private User user;

  @Column(name = "category_id")
  private long categoryId;

  @JdbcTypeCode(SqlTypes.ARRAY)
  @Column(name = "notes", columnDefinition = "text[]")
  private List<String> notes = new ArrayList<>();

  @Column(name = "timecreated")
  private long timeCreated = System.currentTimeMillis();

  public Long getId() {
    return id;
  }

  public User getUser() {
    return user;
  }

  public void setUser(User user) {
    this.user = user;
  }

  public long getCategoryId() {
    return categoryId;
  }

  public void setCategoryId(long categoryId) {
    this.categoryId = categoryId;
  }

  public List<String> getNotes() {
    return notes;
  }

  public void setNotes(List<String> notes) {
    this.notes = notes;
  }

  public long getTimeCreated() {
    return timeCreated;
  }
}
