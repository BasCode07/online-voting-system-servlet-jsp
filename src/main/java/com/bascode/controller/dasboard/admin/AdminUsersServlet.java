package com.bascode.controller.dasboard.admin;



import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.bascode.model.entity.User;
import com.bascode.model.enums.Role;

@WebServlet("/admin/users")
public class AdminUsersServlet extends HttpServlet {

 
	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // ===============================
        // ADMIN SECURITY CHECK
        // ===============================
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            // ===============================
            // LOAD ALL USERS
            // ===============================
            List<User> users = em.createQuery(
                    "SELECT u FROM User u ORDER BY u.id DESC",
                    User.class)
                    .getResultList();

            request.setAttribute("users", users);

        }catch (Exception e) {
			e.printStackTrace();
		}
        finally {
            em.close();
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp")
                .forward(request, response);
    }
}

