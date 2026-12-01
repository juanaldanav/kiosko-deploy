// src/hooks/usePromociones.js - VERSIÓN SIMPLIFICADA SIN CÁLCULOS
import { useState, useEffect } from 'react';

// Bebidas que aplican para Hora Feliz
const BEBIDAS_HORA_FELIZ = [
  'VANILLA ICED',
  'ICED DIRTY CHAI',
  'ICED DIRTY MATCHA',
  'OATMILK COLD BREW',
  'COLD BREW LIMON',
  'COLD BREW LIMÓN',
  'ICED CHAI',
  'ICED MATCHA',
  'ICED TARO',
  'ICED VAINILLA',
  'ICED VANILLA',
  'REFRESHER FRESA',
  'REFRESHER MANGO',
  'REFRESHER UVOLA',
  'ICED CARAMEL MACCHIATO',
  'ICED COFFEE',
  'COLD BREW',
  'CHOCOLATE A LAS ROCAS',
  'AMERICANO LIMON',
  'AMERICANO LIMÓN',
  'COCO PINK',
  'A LAS ROCAS',
  'ROCAS'
];

// 1-dic: comunicado de mkt (28-nov) dio de baja Hora Feliz y las promos de martes a viernes.
// En false no se marca ningun producto ni sale la tarjeta del dia; los combos siguen.
const PROMOS_POR_DIA = false;

export const usePromociones = (items) => {
  const [promocionDelDia, setPromocionDelDia] = useState(null);
  
  // Detectar promoción del día
  useEffect(() => {
    const ahora = new Date();
    const dia = ahora.getDay();
    const hora = ahora.getHours();
    const minutos = ahora.getMinutes();
    const horaActual = hora + minutos / 60;
    
    const promociones = {
      0: null, // Domingo
      1: horaActual >= 12 && horaActual < 16.25 ? {
        tipo: 'HORA_FELIZ',
        titulo: "Hora Feliz",
        descripcion: "Bebidas a las rocas"
      } : null,
      2: {
        tipo: 'MINIPOSTRES_6X4',
        titulo: "Martes de Minipostres",
        descripcion: "6x4 en minipostres"
      },
      3: {
        tipo: 'REBANADAS_2X180',
        titulo: "Miercoles de Rebanadas",
        descripcion: "2 rebanadas por $149"
      },
      4: {
        tipo: 'ROLES_2X130',
        titulo: "Jueves de Roles",
        descripcion: "2 roles por $130"
      },
      5: horaActual >= 12 && horaActual < 16.25 ? {
        tipo: 'HORA_FELIZ',
        titulo: "Hora Feliz",
        descripcion: "Bebidas a las rocas"
      } : null,
      6: null // Sábado
    };
    
    setPromocionDelDia(PROMOS_POR_DIA ? promociones[dia] : null);
  }, []);

  // Función para detectar si es bebida a las rocas
  const esBebidaALasRocas = (nombre) => {
    const nombreUpper = nombre.toUpperCase();
    return BEBIDAS_HORA_FELIZ.some(bebida => {
      if (nombreUpper.includes(bebida)) return true;
      const bebidaSinEspacios = bebida.replace(/\s+/g, '');
      const nombreSinEspacios = nombreUpper.replace(/\s+/g, '');
      return nombreSinEspacios.includes(bebidaSinEspacios);
    });
  };

  // Solo talla Grande aplica para Hora Feliz (no Mediano ni XL)
  const esTallaGrande = (item) => {
    const talla = String(item?.talla || item?.selectedSize || '').toUpperCase().trim();
    if (!talla) return false;
    if (talla.includes('XL') || talla.includes('EXTRA GRANDE') || talla.includes('X GRANDE')) return false;
    return talla === 'GRANDE' || talla.includes(' GRANDE') || talla.startsWith('GRANDE ');
  };

  // Marcar items con promoción (solo visual)
  const itemsConDescuento = items.map(item => {
    if (!PROMOS_POR_DIA) return { ...item, tienePromo: false, tipoPromo: null, mensajePromo: '' };
    const nombreUpper = (item.nombre || '').toUpperCase();
    let tienePromo = false;
    let tipoPromo = null;
    let mensajePromo = '';

    const ahora = new Date();
    const dia = ahora.getDay();
    const hora = ahora.getHours();
    const minutos = ahora.getMinutes();
    const horaActual = hora + minutos / 60;

    // Hora Feliz - Lunes a Viernes 12:00-16:15
    // Restricciones: solo talla Grande, no temporada, no proteína
    if (dia >= 1 && dia <= 5 && horaActual >= 12 && horaActual < 16.25) {
      const esTem = item.isSeasonal === true;
      const nombreTieneProtein = nombreUpper.includes('PROTEINA') || nombreUpper.includes('PROTEÍNA');
      const modTieneProtein = Array.isArray(item.modificadores) &&
        item.modificadores.some(m => {
          const nom = (m?.opcion?.nombre || m?.opcion?.name || '').toUpperCase();
          return nom.includes('PROTEINA') || nom.includes('PROTEÍNA');
        });
      if (esBebidaALasRocas(item.nombre) && esTallaGrande(item) && !esTem && !nombreTieneProtein && !modTieneProtein) {
        tienePromo = true;
        tipoPromo = 'HORA_FELIZ';
        mensajePromo = 'Hora Feliz';
      }
    }
    
    // Martes - Minipostres 3x2
    if (dia === 2) {
      if ((nombreUpper.includes('M.') || nombreUpper.includes('MINI')) && 
          !nombreUpper.includes('CHEESECAKE')) {
        tienePromo = true;
        tipoPromo = 'MINIPOSTRES_6X4';
        mensajePromo = '6x4';
      }
    }
    
    // Miércoles - Rebanadas
    if (dia === 3) {
      if (nombreUpper.startsWith('R.') || nombreUpper.includes('REBANADA')) {
        tienePromo = true;
        tipoPromo = 'REBANADAS_2X180';
        mensajePromo = '2x$149';
      }
    }
    
    // Jueves - Roles
    if (dia === 4) {
      // Buscar palabra "ROL" como palabra completa o al inicio/fin
      const esRol = nombreUpper.includes(' ROL ') || 
                    nombreUpper.startsWith('ROL ') || 
                    nombreUpper.endsWith(' ROL') ||
                    nombreUpper === 'ROL' ||
                    nombreUpper.includes('ROLES');
      
      if (esRol) {
        tienePromo = true;
        tipoPromo = 'ROLES_2X130';
        mensajePromo = '2x$130';
      }
    }
    
    return {
      ...item,
      tienePromo,
      tipoPromo,
      mensajePromo
    };
  });
  
  // Detectar combos
  const promocionesAplicadas = [];
  
  const hayAmericano = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('AMERICANO') || nombre.includes('ESPRESSO');
  });
  
  const hayLatte = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('LATTE');
  });
  
  const hayIcedCoffee = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('ICED COFFEE') || nombre.includes('ICED COFFE');
  });
  
  const hayChocolate = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('CHOCOLATE') && nombre.includes('ROCAS');
  });
  
  const hayBaguette = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('BAGUETTE');
  });
  
  const hayCroissant = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('CROISSANT');
  });
  
  const hayDoradito = items.some(item => {
    const nombre = (item.nombre || '').toUpperCase();
    return nombre.includes('DORADITO') || nombre.includes('SANDWICH');
  });
  
  // Detectar combos
  if ((hayAmericano || hayLatte || hayIcedCoffee) && (hayBaguette || hayCroissant)) {
    promocionesAplicadas.push({
      nombre: "Combo detectado",
      tipo: "COMBO"
    });
  }
  
  if (hayChocolate && hayDoradito) {
    promocionesAplicadas.push({
      nombre: "Combo Chocolate + Sandwich",
      tipo: "COMBO"
    });
  }
  
  const hayPromociones = itemsConDescuento.some(i => i.tienePromo) || promocionesAplicadas.length > 0;
  const totalConDescuento = items.reduce((sum, item) => sum + (item.totalItem || 0), 0);

  return {
    promocionDelDia,
    itemsConDescuento,
    totalDescuento: 0, // No calculamos descuentos
    promocionesAplicadas,
    totalConDescuento,
    hayPromociones
  };
};