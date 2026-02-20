package com.bascode.controller.conterst;

import jakarta.persistence.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;

import com.bascode.model.entity.Contester;
import com.bascode.model.entity.User;
import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Position;
import com.bascode.model.enums.Role;
import com.bascode.util.FlashMessage;

/**
 * Handles contest application.
 *
 * Only logged-in users can apply.
 * Creates a Contester entity linked to User.
 */
/**
 * ApplyToContestServlet
 *
 * Allows authenticated USER role to apply as a contester.
 * Application is saved with PENDING status.
 *
 * Business Rules:
 *  - Only logged-in USER can apply
 *  - Email must be verified
 *  - User can apply only once
 *  - Maximum 3 APPROVED contesters per position
 */
@WebServlet("/contest/apply")
public class ApplyToContestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /**
     * Handles displaying the application form.
     * Protected: Only logged-in USER role allowed.
     */
    @Override
    protected void doGet(HttpServletRequest request,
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

        // Send all available positions to the JSP
        request.setAttribute("positions", Position.values());

        request.getRequestDispatcher(
                "/WEB-INF/views/contest/apply.jsp")
                .forward(request, response);
    }

    /**
     * Handles application submission.
     */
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

        Long userId = (Long) session.getAttribute("userId");

        // ===== INPUT VALIDATION =====
        String positionStr = request.getParameter("position");
        String positionReason = request.getParameter("positionReason");

        if (positionStr == null || positionStr.isBlank()) {
           FlashMessage.error(request,
                    "Please select a position.");
           response.sendRedirect(
                   request.getContextPath() + "/contest/apply");
            return;
        }

        if (positionReason == null || positionReason.isBlank()) {
            FlashMessage.error(request,
                    "Reason for contesting is required.");
            response.sendRedirect(
                    request.getContextPath() + "/contest/apply");
            return;
        }
        
        if (positionReason != null && positionReason.length() > 500) {
            FlashMessage.error(request, "Reason is too long (maximum 500 characters).");
            response.sendRedirect(request.getContextPath() + "/contest/apply");
            return;
        }

        Position position;

        try {
            position = Position.valueOf(positionStr);
        } catch (Exception e) {
            FlashMessage.error(request,
                    "Invalid position selected.");
            response.sendRedirect(
                    request.getContextPath() + "/contest/apply");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            User user = em.find(User.class, userId);

            if (user == null) {
                response.sendRedirect(
                        request.getContextPath() + "/auth/login");
                return;
            }

           
            if (!user.isEmailVerified()) {
                FlashMessage.error(request,
                        "Verify your email before applying.");
                response.sendRedirect(
                        request.getContextPath() + "/contest/apply");
                return;
            }
            
            if (user.getDateOfBirth()
                    .isAfter(LocalDate.now().minusYears(18))) {
                FlashMessage.error(request,
                        "You must be at least 18 years old to apply.");
                response.sendRedirect(
                        request.getContextPath() + "/voter/dashboard");
                return;
            }

            
            
         // ===== BUSINESS RULE 2: USER CAN APPLY ONLY ONCE =====
            Long existingCount = em.createQuery(
                    "SELECT COUNT(c) FROM Contester c " +
                    "WHERE c.user.id = :userId " +
                    "AND (c.status = :pending OR c.status = :approved)",
                    Long.class)
                    .setParameter("userId", userId)
                    .setParameter("pending", ContesterStatus.PENDING)
                    .setParameter("approved", ContesterStatus.APPROVED)
                    .getSingleResult();

            if (existingCount > 0) {
                FlashMessage.error(request,
                    "You already have an active application.");
                response.sendRedirect(request.getContextPath()
                        + "/voter/dashboard");
                return;
            }
            

            // ===== BUSINESS RULE 3: MAX 3 APPROVED PER POSITION =====
            Long approvedCount = em.createQuery(
                    "SELECT COUNT(c) FROM Contester c " +
                    "WHERE c.position = :position " +
                    "AND c.status = :status",
                    Long.class)
                    .setParameter("position", position)
                    .setParameter("status",
                            ContesterStatus.APPROVED)
                    .getSingleResult();

            if (approvedCount >= 3) {
                FlashMessage.error(request,
                        "Maximum approved contesters reached for this position.");
                response.sendRedirect(
                        request.getContextPath() + "/contest/apply");
                return;
            }
            

            // ===== CREATE NEW CONTESTER APPLICATION =====
            Contester contester = new Contester();
            contester.setUser(user);
            contester.setPosition(position);
            contester.setStatus(ContesterStatus.PENDING);
            contester.setCreatedAt(LocalDateTime.now());
            contester.setReasonForPosition(positionReason);
            contester.setRejectionReason(null);

            em.getTransaction().begin();
            em.persist(contester);
            em.getTransaction().commit();

            FlashMessage.success(request,
                    "Application submitted successfully. Await admin approval.");
            response.sendRedirect(
                    request.getContextPath() + "/voter/dashboard");

        } catch (Exception e) {

            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            
            e.printStackTrace();
            FlashMessage.error(request,
                    "A system error occurred. Please try again.");
            response.sendRedirect(
                    request.getContextPath() + "/contest/apply");

        } finally {
            em.close();
        }
    }
}


