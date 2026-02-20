package com.bascode.controller.dasboard;

import java.io.IOException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import com.bascode.model.entity.Contester;
import com.bascode.model.entity.User;
import com.bascode.model.entity.Vote;
import com.bascode.model.enums.ContesterStatus;
import com.bascode.model.enums.Position;
import com.bascode.model.enums.Role;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * VoterDashboardServlet
 *
 * Displays the dashboard for authenticated USER role.
 *
 * Responsibilities:
 *  - Enforce session & role protection
 *  - Load approved contesters
 *  - Group contesters by position
 *  - Forward data to dashboard view
 */
@WebServlet("/voter/dashboard")
public class VoterDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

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
        
        Long userId = (Long) session.getAttribute("userId");

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
        	
        	   // 1. Fetch the logged-in User and their relationships
            User currentUser = em.find(User.class, userId);
            
            // 2. Add user info to the request
            request.setAttribute("user", currentUser);
        	
            
            List<Position> votedPositions = em.createQuery(
            	    "SELECT v.position FROM Vote v WHERE v.voter.id = :voterId", Position.class)
            	    .setParameter("voterId", userId)
            	    .getResultList();


            // ===== LOAD ALL APPROVED CONTESTERS =====
            List<Contester> approvedContesters =
                    em.createQuery(
                            "SELECT c FROM Contester c " +
                            "WHERE c.status = :status " +
                            "ORDER BY c.position",
                            Contester.class)
                      .setParameter("status",
                              ContesterStatus.APPROVED)
                      .getResultList();

            // ===== GROUP BY POSITION =====
            Map<Position, List<Contester>> groupedContesters =
                    approvedContesters.stream()
                            .collect(Collectors.groupingBy(
                                    Contester::getPosition));
            
            
            Contester activeApplication = em.createQuery(
                    "SELECT c FROM Contester c " +
                    "WHERE c.user.id = :userId " +
                    "AND (c.status = :pending OR c.status = :approved) " +
                    "ORDER BY c.id DESC",
                    Contester.class)
                    .setParameter("userId", userId)
                    .setParameter("pending", ContesterStatus.PENDING)
                    .setParameter("approved", ContesterStatus.APPROVED)
                    .setMaxResults(1)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);
            request.setAttribute("activeApplication", activeApplication);	

           
            
            Contester lastRejected = em.createQuery(
                    "SELECT c FROM Contester c " +
                    "WHERE c.user.id = :userId " +
                    "AND c.status = :denied " +
                    "ORDER BY c.id DESC",
                    Contester.class)
                    .setParameter("userId", userId)
                    .setParameter("denied", ContesterStatus.DENIED)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);
            request.setAttribute("lastRejected", lastRejected);
            
            
            
            
         // ===============================
         // LOAD APPROVED CONTESTERS (FOR RESULT TABLE)
         // ===============================
         List<Contester> approvedContesterVote = em.createQuery(
                 "SELECT c FROM Contester c " +
                 "JOIN FETCH c.user " +
                 "WHERE c.status = :status " +
                 "ORDER BY c.position",
                 Contester.class)
                 .setParameter("status", ContesterStatus.APPROVED)
                 .getResultList();

         // ===============================
         // TOTAL APPROVED COUNT
         // ===============================
         Long totalApproved = em.createQuery(
                 "SELECT COUNT(c) FROM Contester c WHERE c.status = :status",
                 Long.class)
                 .setParameter("status", ContesterStatus.APPROVED)
                 .getSingleResult();

         // ===============================
         // VOTE COUNT PER CONTESTER
         // ===============================
         List<Object[]> voteResults = em.createQuery(
                 "SELECT v.contester.id, COUNT(v) " +
                 "FROM Vote v GROUP BY v.contester.id",
                 Object[].class)
                 .getResultList();

         Map<Long, Long> voteMap = new HashMap<>();
         for (Object[] row : voteResults) {
             Long contesterId = (Long) row[0];
             Long voteCount = (Long) row[1];
             voteMap.put(contesterId, voteCount);
         }

         // ===============================
         // SEND TO JSP
         // ===============================
         request.setAttribute("approvedContesterVote", approvedContesterVote);
         request.setAttribute("totalApproved", totalApproved);
         request.setAttribute("voteMap", voteMap);

         
      // ===== AGE ELIGIBILITY CHECK =====
         boolean isEligibleToVote = !currentUser.getDateOfBirth()
                 .isAfter(LocalDate.now().minusYears(18));
         
         request.setAttribute("isEligibleToVote", isEligibleToVote);
            
            
            
            
            

            request.setAttribute("groupedContesters",
                    groupedContesters);

            request.setAttribute("positions",
                    Position.values());
            
            request.setAttribute("votedPositions", votedPositions);
            
            request.getRequestDispatcher(
                    "/WEB-INF/views/voter/dashboard.jsp")
                    .forward(request, response);

        } finally {
            em.close();
        }
    }
}

