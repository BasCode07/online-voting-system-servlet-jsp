package com.bascode.controller.dasboard.admin;

import java.io.IOException;

import com.bascode.model.entity.User;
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

@WebServlet("/admin/user/promote")
public class PromoteUserServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("role") != Role.ADMIN) {

            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        Long userId = Long.parseLong(request.getParameter("id"));

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            em.getTransaction().begin();

            User user = em.find(User.class, userId);

            if (user != null && user.getRole() == Role.USER) {
                user.setRole(Role.ADMIN);
            }

            em.getTransaction().commit();
            FlashMessage.success(request, user.getRole()+ " "+user.getFullName()+" has been promoted successfully.");

        }catch (Exception e) {
        	FlashMessage.error(request, "Error promoting this user");
			e.printStackTrace();
		}
        finally {
            em.close();
        }

        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}

