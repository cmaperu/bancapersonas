<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Banco Nacional - Consulta Avanzada de Saldos</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .adv-filter-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 14px;
            margin-bottom: 16px;
        }
        .adv-filter-grid .form-group label {
            font-size: 0.8rem;
            font-weight: 600;
            color: var(--primary);
            margin-bottom: 4px;
        }
        .adv-filter-grid input[type="number"],
        .adv-filter-grid input[type="date"],
        .adv-filter-grid select {
            width: 100%;
            padding: 9px 12px;
            border: 1.5px solid var(--border);
            border-radius: var(--radius-sm);
            font-size: 0.9rem;
            color: var(--text);
            background: var(--white);
            transition: border-color 0.18s, box-shadow 0.18s;
        }
        .adv-filter-grid input:focus,
        .adv-filter-grid select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(26,58,107,0.10);
        }
        .filter-chips {
            display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 20px;
        }
        .chip {
            display: inline-flex; align-items: center; gap: 6px;
            background: var(--primary); color: var(--white);
            padding: 4px 12px; border-radius: 20px; font-size: 0.78rem; font-weight: 600;
        }
        .chip-remove {
            cursor: pointer; opacity: 0.75; font-size: 1rem; line-height: 1;
            text-decoration: none; color: inherit;
        }
        .chip-remove:hover { opacity: 1; }
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 14px;
            margin-top: 24px;
        }
        .summary-card {
            background: var(--white);
            border-radius: var(--radius);
            padding: 16px 20px;
            box-shadow: var(--shadow);
            border-left: 4px solid var(--gold);
        }
        .summary-card .s-label {
            font-size: 0.78rem; font-weight: 600; color: var(--text-muted);
            text-transform: uppercase; letter-spacing: 0.4px;
        }
        .summary-card .s-value {
            font-size: 1.3rem; font-weight: 700;
            color: var(--primary); margin-top: 4px;
        }
        .data-table th.sortable { cursor: pointer; user-select: none; }
        .data-table th.sortable:hover { background: var(--primary-dark); }
        .sort-arrow { font-size: 0.7rem; margin-left: 4px; opacity: 0.7; }
        .estado-ACTIVA   { background: var(--success-bg); color: var(--success); }
        .estado-INACTIVA { background: var(--warning-bg); color: var(--warning); }
        .estado-BLOQUEADA{ background: var(--error-bg);   color: var(--error); }
    </style>
</head>
<body>
<jsp:include page="header.jsp"/>

<main class="main-content">
    <div class="page-header">
        <a href="${pageContext.request.contextPath}/home" class="back-link">← Volver</a>
        <h1>⚙️ Consulta Avanzada de Saldos</h1>
        <p class="page-subtitle">Aplica múltiples filtros y personaliza el ordenamiento de tus cuentas</p>
    </div>

    <%-- ===== PANEL DE FILTROS ===== --%>
    <section class="section">
        <div class="filter-container">
            <form method="get" action="${pageContext.request.contextPath}/consulta/saldos-avanzado" id="frmFiltros">

                <h3 style="font-size:0.95rem; font-weight:700; color:var(--primary); margin-bottom:14px;">
                    Filtros de búsqueda
                </h3>

                <div class="adv-filter-grid">

                    <%-- Tipo de cuenta --%>
                    <div class="form-group">
                        <label for="tipo">Tipo de cuenta</label>
                        <select name="tipo" id="tipo">
                            <option value="TODAS"    ${pTipo == 'TODAS'     ? 'selected' : ''}>Todas</option>
                            <option value="AHORROS"  ${pTipo == 'AHORROS'   ? 'selected' : ''}>Ahorros</option>
                            <option value="CORRIENTE"${pTipo == 'CORRIENTE' ? 'selected' : ''}>Corriente</option>
                        </select>
                    </div>

                    <%-- Moneda --%>
                    <div class="form-group">
                        <label for="moneda">Moneda</label>
                        <select name="moneda" id="moneda">
                            <option value="TODAS"${pMoneda == 'TODAS' ? 'selected' : ''}>Todas</option>
                            <option value="PEN"  ${pMoneda == 'PEN'   ? 'selected' : ''}>Soles (PEN)</option>
                            <option value="USD"  ${pMoneda == 'USD'   ? 'selected' : ''}>Dólares (USD)</option>
                        </select>
                    </div>

                    <%-- Estado --%>
                    <div class="form-group">
                        <label for="estado">Estado</label>
                        <select name="estado" id="estado">
                            <option value="TODAS"    ${pEstado == 'TODAS'     ? 'selected' : ''}>Todos</option>
                            <option value="ACTIVA"   ${pEstado == 'ACTIVA'    ? 'selected' : ''}>Activa</option>
                            <option value="INACTIVA" ${pEstado == 'INACTIVA'  ? 'selected' : ''}>Inactiva</option>
                            <option value="BLOQUEADA"${pEstado == 'BLOQUEADA' ? 'selected' : ''}>Bloqueada</option>
                        </select>
                    </div>

                    <%-- Saldo mínimo --%>
                    <div class="form-group">
                        <label for="saldoMin">Saldo disponible mínimo</label>
                        <input type="number" name="saldoMin" id="saldoMin"
                               placeholder="Ej. 1000.00" step="0.01" min="0"
                               value="${not empty pSaldoMin ? pSaldoMin : ''}">
                    </div>

                    <%-- Saldo máximo --%>
                    <div class="form-group">
                        <label for="saldoMax">Saldo disponible máximo</label>
                        <input type="number" name="saldoMax" id="saldoMax"
                               placeholder="Ej. 50000.00" step="0.01" min="0"
                               value="${not empty pSaldoMax ? pSaldoMax : ''}">
                    </div>

                    <%-- Fecha apertura desde --%>
                    <div class="form-group">
                        <label for="fechaDesde">Fecha apertura desde</label>
                        <input type="date" name="fechaDesde" id="fechaDesde"
                               value="${pFechaDesde}">
                    </div>

                    <%-- Fecha apertura hasta --%>
                    <div class="form-group">
                        <label for="fechaHasta">Fecha apertura hasta</label>
                        <input type="date" name="fechaHasta" id="fechaHasta"
                               value="${pFechaHasta}">
                    </div>

                    <%-- Ordenar por --%>
                    <div class="form-group">
                        <label for="ordenarPor">Ordenar por</label>
                        <select name="ordenarPor" id="ordenarPor">
                            <option value="tipo_cuenta"     ${pOrdenarPor == 'tipo_cuenta'     ? 'selected' : ''}>Tipo de cuenta</option>
                            <option value="numero_cuenta"   ${pOrdenarPor == 'numero_cuenta'   ? 'selected' : ''}>Número de cuenta</option>
                            <option value="moneda"          ${pOrdenarPor == 'moneda'           ? 'selected' : ''}>Moneda</option>
                            <option value="saldo_disponible"${pOrdenarPor == 'saldo_disponible' ? 'selected' : ''}>Saldo disponible</option>
                            <option value="saldo"           ${pOrdenarPor == 'saldo'            ? 'selected' : ''}>Saldo total</option>
                            <option value="fecha_apertura"  ${pOrdenarPor == 'fecha_apertura'   ? 'selected' : ''}>Fecha apertura</option>
                        </select>
                    </div>

                    <%-- Dirección --%>
                    <div class="form-group">
                        <label for="direccion">Dirección</label>
                        <select name="direccion" id="direccion">
                            <option value="ASC" ${pDireccion == 'ASC'  ? 'selected' : ''}>Ascendente ↑</option>
                            <option value="DESC"${pDireccion == 'DESC' ? 'selected' : ''}>Descendente ↓</option>
                        </select>
                    </div>

                </div><%-- /adv-filter-grid --%>

                <div style="display:flex; gap:10px; justify-content:flex-end; padding-top:12px; border-top:1px solid var(--border);">
                    <a href="${pageContext.request.contextPath}/consulta/saldos-avanzado"
                       class="btn btn-outline btn-sm">Limpiar filtros</a>
                    <button type="submit" class="btn btn-primary btn-sm">
                        🔎 Aplicar filtros
                    </button>
                </div>

            </form>
        </div>
    </section>

    <%-- ===== CHIPS DE FILTROS ACTIVOS ===== --%>
    <c:if test="${hayFiltros}">
        <div class="filter-chips">
            <c:if test="${pTipo != 'TODAS' && not empty pTipo}">
                <span class="chip">Tipo: ${pTipo}</span>
            </c:if>
            <c:if test="${pMoneda != 'TODAS' && not empty pMoneda}">
                <span class="chip">Moneda: ${pMoneda}</span>
            </c:if>
            <c:if test="${pEstado != 'TODAS' && not empty pEstado}">
                <span class="chip">Estado: ${pEstado}</span>
            </c:if>
            <c:if test="${not empty pSaldoMin}">
                <span class="chip">Saldo min: ${pSaldoMin}</span>
            </c:if>
            <c:if test="${not empty pSaldoMax}">
                <span class="chip">Saldo max: ${pSaldoMax}</span>
            </c:if>
            <c:if test="${not empty pFechaDesde}">
                <span class="chip">Desde: ${pFechaDesde}</span>
            </c:if>
            <c:if test="${not empty pFechaHasta}">
                <span class="chip">Hasta: ${pFechaHasta}</span>
            </c:if>
        </div>
    </c:if>

    <%-- ===== RESULTADOS ===== --%>
    <section class="section">
        <h2 class="section-title">
            Resultados
            <c:if test="${not empty cuentas}">
                <span style="font-size:0.82rem; font-weight:400; color:var(--text-muted); margin-left:10px;">
                    ${cuentas.size()} cuenta${cuentas.size() != 1 ? 's' : ''} encontrada${cuentas.size() != 1 ? 's' : ''}
                </span>
            </c:if>
        </h2>

        <c:choose>
            <c:when test="${empty cuentas}">
                <div class="empty-state">
                    <p style="font-size:1.05rem; margin-bottom:8px;">
                        <c:choose>
                            <c:when test="${hayFiltros}">
                                No se encontraron cuentas con los filtros aplicados.
                            </c:when>
                            <c:otherwise>
                                No tienes cuentas registradas.
                            </c:otherwise>
                        </c:choose>
                    </p>
                    <c:if test="${hayFiltros}">
                        <a href="${pageContext.request.contextPath}/consulta/saldos-avanzado"
                           class="btn btn-outline btn-sm" style="margin-top:10px;">
                            Limpiar filtros
                        </a>
                    </c:if>
                </div>
            </c:when>

            <c:otherwise>

                <%-- Tarjetas resumen --%>
                <div class="accounts-grid" style="margin-bottom:32px;">
                    <c:forEach var="cuenta" items="${cuentas}">
                        <div class="account-card ${cuenta.tipoCuenta == 'AHORROS' ? 'card-savings' : 'card-current'}">
                            <div class="account-card-header">
                                <span class="account-type">${cuenta.tipoCuenta}</span>
                                <span class="account-currency">${cuenta.moneda}</span>
                            </div>
                            <div class="account-number">${cuenta.numeroCuentaFormateado()}</div>
                            <div class="account-balance-label">Saldo disponible</div>
                            <div class="account-balance">
                                ${cuenta.moneda == 'PEN' ? 'S/' : '$'}
                                <fmt:formatNumber value="${cuenta.saldoDisponible}" type="number" minFractionDigits="2"/>
                            </div>
                            <div class="account-total">
                                Total:
                                <fmt:formatNumber value="${cuenta.saldo}" type="number" minFractionDigits="2"/>
                                ${cuenta.moneda}
                                &nbsp;·&nbsp;
                                <span style="font-size:0.72rem; opacity:0.8;">${cuenta.estado}</span>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <%-- Tabla detalle --%>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>N° Cuenta</th>
                                <th>CCI</th>
                                <th>Tipo</th>
                                <th>Moneda</th>
                                <th>Saldo Total</th>
                                <th>Saldo Disponible</th>
                                <th>Estado</th>
                                <th>Fecha Apertura</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="cuenta" items="${cuentas}">
                                <tr>
                                    <td><strong>${cuenta.numeroCuentaFormateado()}</strong></td>
                                    <td style="font-size:0.8rem; color:var(--text-muted);">${cuenta.cci}</td>
                                    <td>
                                        <span class="badge ${cuenta.tipoCuenta == 'AHORROS' ? 'badge-info' : 'badge-primary'}">
                                            ${cuenta.tipoCuenta}
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge badge-primary">${cuenta.moneda}</span>
                                    </td>
                                    <td class="amount">
                                        <fmt:formatNumber value="${cuenta.saldo}" type="number" minFractionDigits="2"/>
                                    </td>
                                    <td class="amount" style="font-weight:700; color:var(--primary);">
                                        <fmt:formatNumber value="${cuenta.saldoDisponible}" type="number" minFractionDigits="2"/>
                                    </td>
                                    <td>
                                        <span class="badge estado-${cuenta.estado}">${cuenta.estado}</span>
                                    </td>
                                    <td>
                                        <fmt:formatDate value="${cuenta.fechaApertura}" pattern="dd/MM/yyyy"/>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <%-- Resumen de totales --%>
                <div class="summary-grid">
                    <div class="summary-card">
                        <div class="s-label">Cuentas encontradas</div>
                        <div class="s-value">${cuentas.size()}</div>
                    </div>

                    <c:set var="totalPEN" value="0"/>
                    <c:forEach var="c" items="${cuentas}">
                        <c:if test="${c.moneda == 'PEN'}">
                            <c:set var="totalPEN" value="${totalPEN + c.saldoDisponible}"/>
                        </c:if>
                    </c:forEach>
                    <c:if test="${totalPEN > 0}">
                        <div class="summary-card">
                            <div class="s-label">Total disponible PEN</div>
                            <div class="s-value">
                                S/ <fmt:formatNumber value="${totalPEN}" type="number" minFractionDigits="2"/>
                            </div>
                        </div>
                    </c:if>

                    <c:set var="totalUSD" value="0"/>
                    <c:forEach var="c" items="${cuentas}">
                        <c:if test="${c.moneda == 'USD'}">
                            <c:set var="totalUSD" value="${totalUSD + c.saldoDisponible}"/>
                        </c:if>
                    </c:forEach>
                    <c:if test="${totalUSD > 0}">
                        <div class="summary-card">
                            <div class="s-label">Total disponible USD</div>
                            <div class="s-value">
                                $ <fmt:formatNumber value="${totalUSD}" type="number" minFractionDigits="2"/>
                            </div>
                        </div>
                    </c:if>

                    <c:set var="cuentasActivas" value="0"/>
                    <c:forEach var="c" items="${cuentas}">
                        <c:if test="${c.estado == 'ACTIVA'}"><c:set var="cuentasActivas" value="${cuentasActivas + 1}"/></c:if>
                    </c:forEach>
                    <div class="summary-card">
                        <div class="s-label">Cuentas activas</div>
                        <div class="s-value">${cuentasActivas}</div>
                    </div>

                    <c:set var="cuentasNoActivas" value="0"/>
                    <c:forEach var="c" items="${cuentas}">
                        <c:if test="${c.estado != 'ACTIVA'}"><c:set var="cuentasNoActivas" value="${cuentasNoActivas + 1}"/></c:if>
                    </c:forEach>
                    <c:if test="${cuentasNoActivas > 0}">
                        <div class="summary-card" style="border-left-color:var(--error);">
                            <div class="s-label">Inactivas / Bloqueadas</div>
                            <div class="s-value" style="color:var(--error);">${cuentasNoActivas}</div>
                        </div>
                    </c:if>
                </div>

            </c:otherwise>
        </c:choose>
    </section>
</main>

<footer class="app-footer">
    <p>&copy; 2024 Banco Nacional. Todos los derechos reservados.</p>
</footer>
</body>
</html>
