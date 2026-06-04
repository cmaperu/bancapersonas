package com.banca.controller;

import com.banca.model.Cuenta;
import com.banca.model.Usuario;
import com.banca.service.CuentaServiceLocal;

import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

@WebServlet("/consulta/saldos-avanzado")
public class ConsultaSaldoAvanzadoServlet extends HttpServlet {

    @EJB
    private CuentaServiceLocal cuentaService;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Usuario usuario = (Usuario) req.getSession().getAttribute("usuario");

        String tipo       = param(req, "tipo");
        String moneda     = param(req, "moneda");
        String estado     = param(req, "estado");
        String ordenarPor = param(req, "ordenarPor");
        String direccion  = param(req, "direccion");

        BigDecimal saldoMin = parseBigDecimal(req.getParameter("saldoMin"));
        BigDecimal saldoMax = parseBigDecimal(req.getParameter("saldoMax"));
        Date fechaDesde     = parseFechaInicio(req.getParameter("fechaDesde"));
        Date fechaHasta     = parseFechaFin(req.getParameter("fechaHasta"));

        if (ordenarPor == null || ordenarPor.isEmpty()) ordenarPor = "tipo_cuenta";
        if (direccion  == null || direccion.isEmpty())  direccion  = "ASC";

        boolean hayFiltros = hayFiltrosActivos(tipo, moneda, estado,
            saldoMin, saldoMax, req.getParameter("fechaDesde"), req.getParameter("fechaHasta"));

        List<Cuenta> cuentas = cuentaService.buscarCuentasConFiltros(
            usuario.getId(), tipo, moneda, estado,
            saldoMin, saldoMax, fechaDesde, fechaHasta,
            ordenarPor, direccion);

        req.setAttribute("cuentas",    cuentas);
        req.setAttribute("hayFiltros", hayFiltros);
        req.setAttribute("pTipo",       nvl(tipo,      "TODAS"));
        req.setAttribute("pMoneda",     nvl(moneda,    "TODAS"));
        req.setAttribute("pEstado",     nvl(estado,    "TODAS"));
        req.setAttribute("pSaldoMin",   req.getParameter("saldoMin"));
        req.setAttribute("pSaldoMax",   req.getParameter("saldoMax"));
        req.setAttribute("pFechaDesde", nvl(req.getParameter("fechaDesde"), ""));
        req.setAttribute("pFechaHasta", nvl(req.getParameter("fechaHasta"), ""));
        req.setAttribute("pOrdenarPor", ordenarPor);
        req.setAttribute("pDireccion",  direccion);

        req.getRequestDispatcher("/WEB-INF/views/consulta-saldo-avanzado.jsp").forward(req, res);
    }

    private String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return (v != null && !v.trim().isEmpty()) ? v.trim() : null;
    }

    private String nvl(String v, String def) {
        return (v != null && !v.trim().isEmpty()) ? v.trim() : def;
    }

    private BigDecimal parseBigDecimal(String v) {
        if (v == null || v.trim().isEmpty()) return null;
        try { return new BigDecimal(v.trim()); } catch (NumberFormatException e) { return null; }
    }

    private Date parseFechaInicio(String v) {
        if (v == null || v.trim().isEmpty()) return null;
        try {
            Date d = new SimpleDateFormat("yyyy-MM-dd").parse(v.trim());
            Calendar c = Calendar.getInstance();
            c.setTime(d);
            c.set(Calendar.HOUR_OF_DAY, 0); c.set(Calendar.MINUTE, 0);
            c.set(Calendar.SECOND, 0);      c.set(Calendar.MILLISECOND, 0);
            return c.getTime();
        } catch (ParseException e) { return null; }
    }

    private Date parseFechaFin(String v) {
        if (v == null || v.trim().isEmpty()) return null;
        try {
            Date d = new SimpleDateFormat("yyyy-MM-dd").parse(v.trim());
            Calendar c = Calendar.getInstance();
            c.setTime(d);
            c.set(Calendar.HOUR_OF_DAY, 23); c.set(Calendar.MINUTE, 59);
            c.set(Calendar.SECOND, 59);       c.set(Calendar.MILLISECOND, 999);
            return c.getTime();
        } catch (ParseException e) { return null; }
    }

    private boolean hayFiltrosActivos(String tipo, String moneda, String estado,
            BigDecimal saldoMin, BigDecimal saldoMax, String fechaDesde, String fechaHasta) {
        return (tipo != null && !"TODAS".equals(tipo))
            || (moneda != null && !"TODAS".equals(moneda))
            || (estado != null && !"TODAS".equals(estado))
            || saldoMin != null || saldoMax != null
            || (fechaDesde != null && !fechaDesde.isEmpty())
            || (fechaHasta != null && !fechaHasta.isEmpty());
    }
}
