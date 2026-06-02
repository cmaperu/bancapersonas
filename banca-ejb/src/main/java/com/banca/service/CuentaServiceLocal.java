package com.banca.service;

import com.banca.model.Cuenta;
import java.util.List;

public interface CuentaServiceLocal {
    List<Cuenta> obtenerCuentasUsuario(Long usuarioId);
    Cuenta obtenerCuentaPorNumero(String numeroCuenta);
}
