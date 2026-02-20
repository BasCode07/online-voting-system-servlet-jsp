package com.bascode.controller.dasboard.admin;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.bascode.model.entity.Contester;
import com.bascode.model.entity.User;
import com.bascode.model.enums.ContesterStatus;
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
 * AdminDashboardServlet
 *
 * Displays admin dashboard for managing contesters.
 *
 * Responsibilities:
 *  - Enforce ADMIN role protection
 *  - Load contesters grouped by status
 *  - Focus primarily on PENDING applications
 *  - Forward data to admin dashboard view
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ===== ADMIN SESSION PROTECTION =====
        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(
                request.getContextPath() + "/auth/login");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            // ===== LOAD PENDING CONTESTERS (Primary Focus) =====
            List<Contester> pendingContesters =
                    em.createQuery(
                    		"SELECT c FROM Contester c JOIN FETCH c.user WHERE c.status = :status ORDER BY c.createdAt DESC",
                            Contester.class)
                      .setParameter("status",
                              ContesterStatus.PENDING)
                      .getResultList();

            // ===== LOAD APPROVED CONTESTERS =====
            List<Contester> approvedContesters =
                    em.createQuery(
                    		"SELECT c FROM Contester c JOIN FETCH c.user WHERE c.status = :status ORDER BY c.createdAt DESC",
                            Contester.class)
                      .setParameter("status",
                              ContesterStatus.APPROVED)
                      .getResultList();

            // ===== LOAD DENIED CONTESTERS =====
            List<Contester> deniedContesters =
                    em.createQuery(
                    		"SELECT c FROM Contester c JOIN FETCH c.user WHERE c.status = :status ORDER BY c.createdAt DESC",
                            Contester.class)
                      .setParameter("status",
                              ContesterStatus.DENIED)
                      .getResultList();

            // ===== LOAD SUSPENDED CONTESTERS =====
            List<Contester> suspendedContesters =
                    em.createQuery(
                    		"SELECT c FROM Contester c JOIN FETCH c.user WHERE c.status = :status ORDER BY c.createdAt DESC",
                            Contester.class)
                      .setParameter("status",
                              ContesterStatus.SUSPENDED)
                      .getResultList();

            // ===== SET ATTRIBUTES FOR JSP =====
            request.setAttribute("pendingContesters", pendingContesters);
            request.setAttribute("approvedContesters", approvedContesters);
            request.setAttribute("deniedContesters", deniedContesters);
            request.setAttribute("suspendedContesters", suspendedContesters);
            
          
            
            
            // ===============================
            // 1. GET APPROVED CONTESTERS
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
            // 2. GET TOTAL APPROVED COUNT
            // ===============================
            Long totalApproved = em.createQuery(
                    "SELECT COUNT(c) FROM Contester c WHERE c.status = :status",
                    Long.class)
                    .setParameter("status", ContesterStatus.APPROVED)
                    .getSingleResult();

            // ===============================
            // 3. GET VOTE COUNT PER CONTESTER
            // ===============================
            List<Object[]> voteResults = em.createQuery(
                    "SELECT v.contester.id, COUNT(v) " +
                    "FROM Vote v GROUP BY v.contester.id",
                    Object[].class)
                    .getResultList();

            // Convert to Map for easy lookup
            Map<Long, Long> voteMap = new HashMap<>();

            for (Object[] row : voteResults) {
                Long contesterId = (Long) row[0];
                Long voteCount = (Long) row[1];
                voteMap.put(contesterId, voteCount);
            }

            // ===============================
            // 4. SEND TO JSP
            // ===============================
            request.setAttribute("approvedContesterVote", approvedContesterVote);
            request.setAttribute("totalApproved", totalApproved);
            request.setAttribute("voteMap", voteMap);
            
            
            

                // ===============================
                // 1. LOAD ALL REGISTERED USERS
                // ===============================

                Long totalUsers = em.createQuery(
                        "SELECT COUNT(u) FROM User u",
                        Long.class)
                        .getSingleResult();
                request.setAttribute("totalUsers", totalUsers);
                
                
                List<Contester> allContesters = em.createQuery(
                        "SELECT c FROM Contester c JOIN FETCH c.user ORDER BY c.createdAt DESC",
                        Contester.class)
                        .getResultList();

                request.setAttribute("allContesters", allContesters);
                
                
                Long totalVotes = em.createQuery(
                        "SELECT COUNT(v) FROM Vote v",
                        Long.class)
                        .getSingleResult();

                request.setAttribute("totalVotes", totalVotes);
                
                
            
            request.getRequestDispatcher(
                    "/WEB-INF/views/admin/dashboard.jsp")
                    .forward(request, response);

        }catch (Exception e) {
			e.printStackTrace();
		}
        finally {
            em.close();
        }
    }
}

