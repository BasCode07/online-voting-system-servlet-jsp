package com.bascode.controller.dasboard;

import java.io.IOException;
import java.time.LocalDate;

import com.bascode.model.entity.Contester;
import com.bascode.model.entity.User;
import com.bascode.model.entity.Vote;
import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Position;
import com.bascode.model.enums.Role;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * VoteServlet
 *
 * Handles casting a vote for a contester.
 *
 * Business Rules:
 *  - Only authenticated USER can vote
 *  - Contester must exist
 *  - Contester must be APPROVED
 *  - User can vote only once per position
 *  - Database uniqueness enforces integrity
 */
@WebServlet("/vote/cast")
public class VoteServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ===== SESSION + ROLE PROTECTION =====
        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.USER) {

            response.sendRedirect(
                    request.getContextPath() + "/auth/login");
            return;
        }

        String contesterIdStr = request.getParameter("contesterId");

        if (contesterIdStr == null || contesterIdStr.isBlank()) {
            response.sendRedirect(
                    request.getContextPath() + "/voter/dashboard");
            return;
        }

        Long contesterId;

        try {
            contesterId = Long.parseLong(contesterIdStr);
        } catch (NumberFormatException e) {
            response.sendRedirect(
                    request.getContextPath() + "/voter/dashboard");
            return;
        }

        Long userId = (Long) session.getAttribute("userId");

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            User voter = em.find(User.class, userId);
            Contester contester = em.find(Contester.class, contesterId);

            // ===== VALIDATE ENTITIES =====
            if (voter == null || contester == null) {
                response.sendRedirect(
                        request.getContextPath() + "/voter/dashboard");
                return;
            }
            
            if (voter.getDateOfBirth()
                    .isAfter(LocalDate.now().minusYears(18))) {
            	FlashMessage.error(request, "You must be at least 18 years old to vote.");
            	response.sendRedirect(
            	        request.getContextPath() + "/voter/dashboard");
                return;
            }
            

            // ===== ENSURE CONTESTER IS APPROVED =====
            if (contester.getStatus() != ContesterStatus.APPROVED) {
                response.sendRedirect(
                        request.getContextPath() + "/voter/dashboard");
                return;
            }

            Position position = contester.getPosition();

            // ===== CHECK IF USER ALREADY VOTED FOR THIS POSITION =====
            Long existingVoteCount = em.createQuery(
                    "SELECT COUNT(v) FROM Vote v " +
                    "WHERE v.voter = :voter " +
                    "AND v.position = :position",
                    Long.class)
                    .setParameter("voter", voter)
                    .setParameter("position", position)
                    .getSingleResult();

            if (existingVoteCount > 0) {
                FlashMessage.error(request, "You already voted for this "+position);
                response.sendRedirect(
                        request.getContextPath() + "/voter/dashboard");
                return;
            }

            // ===== CREATE NEW VOTE =====
            Vote vote = new Vote();
            vote.setVoter(voter);
            vote.setContester(contester);
            vote.setPosition(position);

            em.getTransaction().begin();
            em.persist(vote);
            em.getTransaction().commit();
            
            FlashMessage.success(request, "Voted for "+
            contester.getUser().getFullName() +"as the "+position);
            response.sendRedirect(
                    request.getContextPath() + "/voter/dashboard");

        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            e.printStackTrace();
            FlashMessage.error(request, "Error occur while recording vote");
            response.sendRedirect(
                    request.getContextPath() + "/voter/dashboard");

        } finally {
            em.close();
        }
    }
}

