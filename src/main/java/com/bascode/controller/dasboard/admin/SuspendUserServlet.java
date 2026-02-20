package com.bascode.controller.dasboard.admin;

import java.io.IOException;

import com.bascode.model.entity.User;
import com.bascode.model.enums.Role;
import com.bascode.model.enums.UserStatus;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/user/suspend")
public class SuspendUserServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ===== ADMIN PROTECTION =====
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

            if (user == null) {
                FlashMessage.error(request, "User not found.");
                response.sendRedirect(request.getContextPath() + "/admin/users");
                return;
            }

            // ===== TOGGLE STATUS =====
            if (user.getStatus() == UserStatus.SUSPENDED) {

                user.setStatus(UserStatus.ACTIVE);
                FlashMessage.success(request,
                        "User " + user.getFullName() + " has been activated.");

            } else {

                user.setStatus(UserStatus.SUSPENDED);
                FlashMessage.success(request,
                        "User " + user.getFullName() + " has been suspended.");
            }

            em.getTransaction().commit();

        } catch (Exception e) {

            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }

            e.printStackTrace();
            FlashMessage.error(request, "Error updating user status.");

        } finally {
            em.close();
        }

        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}


