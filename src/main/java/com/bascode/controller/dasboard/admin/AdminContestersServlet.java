package com.bascode.controller.dasboard.admin;

import java.io.IOException;
import java.util.List;

import com.bascode.model.entity.Contester;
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

@WebServlet("/admin/contesters")
public class AdminContestersServlet extends HttpServlet{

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
            // LOAD ALL CONTESTERS
            // ===============================
        	  List<Contester> allContesters = em.createQuery(
                      "SELECT c FROM Contester c JOIN FETCH c.user ORDER BY c.createdAt DESC",
                      Contester.class)
                      .getResultList();
        	  
              request.setAttribute("allContesters", allContesters);
              FlashMessage.success(request, "Dashboard loaded successfully for "+ 
              session.getAttribute("role") +" "+ session.getAttribute("fullName"));

        } finally {
            em.close();
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/contesters.jsp")
                .forward(request, response);
    }

}
