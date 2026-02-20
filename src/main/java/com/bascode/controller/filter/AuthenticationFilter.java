package com.bascode.controller.filter;


import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

/**
 * AuthenticationFilter
 *
 * This filter checks whether a user is logged in.
 * If no valid session or user object is found,
 * the request is blocked and redirected to 401 error page.
 */
@WebFilter(urlPatterns = {"/voter/*", "/admin/*"})
public class AuthenticationFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain
    ) throws IOException, ServletException {

        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        HttpSession session = httpRequest.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            httpResponse.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return; 
        }

        chain.doFilter(request, response);
    }
}

