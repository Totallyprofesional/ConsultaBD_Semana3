
-- Tabla 1

SELECT 

-- Número de propiedad
nro_propiedad AS "PROPIEDAD",

-- Dirección en mayúsculas
UPPER(direccion_propiedad) AS "DIRECCION",

-- Formato de dinero para valores
TO_CHAR(valor_arriendo, '$9G999G999') AS "ARRIENDO",

TO_CHAR(valor_gasto_comun, '$999G999') AS "GGCC_ACTUAL",

-- Incremento de 10% para gastos comunes
TO_CHAR(valor_gasto_comun * 1.1, '$999G999') AS "GGCC_AJUSTADO", 

-- Información de ubicación para propiedades 
DECODE(id_comuna,
82, 'Propiedad ubicada en comuna 82',
84, 'Propiedad ubicada en comuna 84',
87, 'Propiedad ubicada en comuna 87'
) AS "UBICACION"

FROM propiedad
-- Filtro para comunas con 3 valores 
WHERE id_comuna IN(82, 84, 87)
-- Filtrar datos nulos para dormitorios
AND nro_dormitorios IS NOT NULL
-- Input para valor de arriendo maximo de una propiedad
AND valor_arriendo < &valor_maximo 

ORDER BY valor_gasto_comun ASC, valor_arriendo DESC;

--------------------------------------------------------------------------------


-- Tabla 2

SELECT

-- Número de propiedad
nro_propiedad AS "Propiedad",

-- Código de arrendatario
numrut_cli AS "Código Arrendatario",

-- Formato de fecha, con nombre de mes acortado y puntos
TO_CHAR(fecini_arriendo, 'DD"."mon"."YYYY') AS "Fecha Inicio Arriendo",

-- Formato de fecha, con nombre de mes acortado y puntos
-- Control de nulos con mensaje
NVL(TO_CHAR(fecter_arriendo, 'DD"."mon"."YYYY'), 'PROPIEDAD ACTUALMENTE ARRENDADA') 
AS "Fecha Término Arriendo", 

-- Cálculo de dias de arriendo, con fechas de termino y fecha actual
TO_CHAR(TRUNC(NVL(fecter_arriendo, SYSDATE)) - 
TRUNC(fecini_arriendo), '9G999') AS "Días Arriendo",

-- Cálculo de años de arriendo, con fechas de termino y fecha actual
EXTRACT(YEAR FROM NVL(fecter_arriendo, SYSDATE)) - 
EXTRACT(YEAR FROM fecini_arriendo) AS "Años Arriendo",

-- Case para determinar distintos tipos de cliente, en torno a los años de arriendo
CASE  
    WHEN EXTRACT(YEAR FROM NVL(fecter_arriendo, SYSDATE)) - 
    EXTRACT(YEAR FROM fecini_arriendo) >= 10 THEN 'COMPROMISO DE VENTA'

    WHEN EXTRACT(YEAR FROM NVL(fecter_arriendo, SYSDATE)) -
    EXTRACT(YEAR FROM fecini_arriendo) BETWEEN 5 AND 9 THEN 'CLIENTE ANTIGUO'
    
    ELSE 'CLIENTE NUEVO'  
END  
AS "Clasificación Estado" 

FROM arriendo_propiedad
-- Filtro de dias de arriendo promedio, mediante input 
WHERE TRUNC(NVL(fecter_arriendo, SYSDATE)) - 
TRUNC(fecini_arriendo) > &dias_arriendo_promedio

-- Orden descendente por dias arrendados 
ORDER BY TRUNC(NVL(fecter_arriendo, SYSDATE)) - TRUNC(fecini_arriendo) DESC;

--------------------------------------------------------------------------------


-- Tabla 3

SELECT 

id_tipo_propiedad AS "TIPO PROPIEDAD",

-- Descripcion para tipos de propiedad
DECODE (id_tipo_propiedad,
'A', 'Casa',
'B', 'Departamento',
'C', 'Local',
'D', 'Parcela sin casa',
'E', 'Parcela con casa' 
) AS "DESCRIPCION",

-- AVG para calcular valor promedio de gasto comun
TO_CHAR(ROUND(AVG(valor_gasto_comun)), '$99G999') AS "PROMEDIO GASTO COMUN",

-- COUNT para contar cantidad de propiedades
COUNT(nro_propiedad) AS "CANTIDAD PROPIEDADES",

-- AVG para cálculo de valor arriendo promedio 
TO_CHAR(ROUND(AVG(valor_arriendo)),'$9G999G999') AS "PROMEDIO VALOR ARRIENDO"

FROM propiedad
GROUP BY id_tipo_propiedad
--- Input para valor de arriendo minimo promedio 
HAVING AVG(valor_arriendo) > &valor_arriendo_min

ORDER BY id_tipo_propiedad, AVG(valor_arriendo) DESC;


