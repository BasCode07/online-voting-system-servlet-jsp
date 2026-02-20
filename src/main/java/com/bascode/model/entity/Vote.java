package com.bascode.model.entity;

import com.bascode.model.enums.Position;

import jakarta.persistence.*;

@Entity
@Table(
    name = "votes",
    uniqueConstraints = @UniqueConstraint(columnNames = "voter_id")
)
public class Vote {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * A user can have multiple votes (one per position),
     * so this must be ManyToOne.
     */
    @ManyToOne
    @JoinColumn(name = "voter_id", nullable = false)
    private User voter;

    /**
     * Many votes can belong to one contester.
     */
    @ManyToOne
    @JoinColumn(name = "contester_id", nullable = false)
    private Contester contester;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Position position;
    
    
    

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public User getVoter() {
		return voter;
	}

	public void setVoter(User voter) {
		this.voter = voter;
	}

	public Contester getContester() {
		return contester;
	}

	public void setContester(Contester contester) {
		this.contester = contester;
	}

	public Position getPosition() {
		return position;
	}

	public void setPosition(Position position) {
		this.position = position;
	}
    
    
}
