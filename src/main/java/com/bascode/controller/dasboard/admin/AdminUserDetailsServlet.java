package com.bascode.controller.dasboard.admin;

import java.io.IOException;

import com.bascode.model.entity.User;
import com.bascode.model.enums.Role;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/user/details")
public class AdminUserDetailsServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ===== ADMIN PROTECTION =====
        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(
                    request.getContextPath() + "/auth/login");
            return;
        }

        String idParam = request.getParameter("id");

        if (idParam == null) {
            response.sendRedirect(
                    request.getContextPath() + "/admin/users");
            return;
        }

        Long userId = Long.parseLong(idParam);

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            User user = em.find(User.class, userId);

            if (user == null) {
                response.sendRedirect(
                        request.getContextPath() + "/admin/users");
                return;
            }

            request.setAttribute("user", user);

            request.getRequestDispatcher(
                    "/WEB-INF/views/admin/user_details.jsp")
                    .forward(request, response);

        } finally {
            em.close();
        }
    }
}
