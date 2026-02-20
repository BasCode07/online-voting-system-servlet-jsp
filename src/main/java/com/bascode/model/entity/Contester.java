package com.bascode.model.entity;

import java.io.Serializable;
import java.time.LocalDateTime;
import java.util.List;

import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Position;

import jakarta.persistence.*;

@Entity
@Table(name = "contesters")
public class Contester implements Serializable{

	private static final long serialVersionUID = 1L;

	@Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne
    private User user;

    @Enumerated(EnumType.STRING)
    private Position position;

    @Enumerated(EnumType.STRING)
    private ContesterStatus status = ContesterStatus.PENDING;

    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(length = 500)
    private String rejectionReason;
    
    @Column(length = 500)
    private String reasonForPosition;
    
    // Add this so that deleting a Contester removes the votes they received
    @OneToMany(mappedBy = "contester", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Vote> receivedVotes;
    
    
	public List<Vote> getReceivedVotes() {
		return receivedVotes;
	}

	public void setReceivedVotes(List<Vote> receivedVotes) {
		this.receivedVotes = receivedVotes;
	}

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public User getUser() {
		return user;
	}

	public void setUser(User user) {
		this.user = user;
	}

	public Position getPosition() {
		return position;
	}

	public void setPosition(Position position) {
		this.position = position;
	}

	public ContesterStatus getStatus() {
		return status;
	}

	public void setStatus(ContesterStatus status) {
		this.status = status;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}

	public String getRejectionReason() {
		return rejectionReason;
	}

	public void setRejectionReason(String rejectionReason) {
		this.rejectionReason = rejectionReason;
	}

	public String getReasonForPosition() {
		return reasonForPosition;
	}

	public void setReasonForPosition(String reasonForPosition) {
		this.reasonForPosition = reasonForPosition;
	}
    
	
    
}
