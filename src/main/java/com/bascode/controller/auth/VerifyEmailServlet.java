package com.bascode.controller.auth;

import java.io.IOException;

import com.bascode.model.entity.User;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/auth/verify")
public class VerifyEmailServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
		
        String code = request.getParameter("code");

        EntityManagerFactory emf = (EntityManagerFactory) getServletContext().getAttribute("emf");
	    EntityManager em = emf.createEntityManager();
	    

        try {
            User user = em.createQuery(
                "SELECT u FROM User u WHERE u.verificationCode = :code",
                User.class
            ).setParameter("code", code)
             .getSingleResult();

            em.getTransaction().begin();
            user.setEmailVerified(true);
            user.setVerificationCode(null);
            em.getTransaction().commit();
            FlashMessage.success(request, "Email verification successful");
            response.sendRedirect(request.getContextPath() + "/auth/login");

        } catch (Exception e) {
        	em.getTransaction().rollback();
            e.printStackTrace();
            request.setAttribute("error", "Invalid verification code");
            request.getRequestDispatcher("/WEB-INF/views/auth/verify.jsp").forward(request, response);
        } finally {
            em.close();
        }
    }

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		 req.getRequestDispatcher("/WEB-INF/views/auth/verify.jsp").forward(req, resp);
	}
}

