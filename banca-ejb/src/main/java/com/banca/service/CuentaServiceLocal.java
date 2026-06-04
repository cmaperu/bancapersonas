package com.banca.service;

import com.banca.model.Cuenta;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public interface CuentaServiceLocal {
    List<Cuenta> obtenerCuentasUsuario(Long usuarioId);
    List<Cuenta> obtenerCuentasUsuarioPorTipo(Long usuarioId, String tipoCuenta);
    Cuenta obtenerCuentaPorNumero(String numeroCuenta);
    List<Cuenta> buscarCuentasConFiltros(Long usuarioId,
        String tipo, String moneda, String estado,
        BigDecimal saldoMin, BigDecimal saldoMax,
        Date fechaDesde, Date fechaHasta,
        String ordenarPor, String direccion);
}
