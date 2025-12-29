SET DATEFIRST 7  
SET ANSI_NULLS OFF  
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
SET LOCK_TIMEOUT-1  
SET QUOTED_IDENTIFIER OFF  
GO 
IF EXISTS (SELECT * FROM SYSOBJECTS WHERE ID=OBJECT_ID('dbo.nvk_vwCompraconGastos') AND type ='V')
DROP VIEW dbo.nvk_vwCompraconGastos
GO
CREATE VIEW dbo.nvk_vwCompraconGastos
AS
SELECT C.ID as id
		,c.Estatus
		,c.Mov
		,c.MovID
		,c.FechaEmision
		,c.Empresa
		,c.Proveedor
		,p.Nombre
		,COALESCE(p.Direccion,'')+' '+COALESCE(p.DireccionNumero,'')+' '+COALESCE(p.DireccionNumeroInt,'') AS Direccion
		,p.Telefonos AS Telefono
		,COALESCE(p.RFC,'') AS RFC
		,cd.Articulo
		,a.Descripcion1
		,cd.Cantidad
		,cd.Costo
		,COALESCE(cd.ValorAduana,0) AS ValorAduana
		,COALESCE(ROUND((((ROUND(CostoInv,4)-Costo)/Costo)*100),4),0) AS 'PGasto'
		,0	AS Gasto
		,'' AS ConceptoGasto
		,'' AS AcreedorGasto
		,0	AS ImporteGasto
		,0	AS ImpuestoGasto
		,'' AS MonedaGasto
		,0	AS TCGasto
		,'' AS Prorrateo
		,'' AS TotalGasto
		,0 AS FechaGasto
		,'' AS Referencia
FROM Compra c
JOIN CompraD cd on cd.id=c.ID
JOIN MovTipo mt ON mt.Modulo = 'COMS' AND mt.Mov = c.Mov
LEFT JOIN Prov p ON p.Proveedor=c.Proveedor
LEFT JOIN Art a ON a.Articulo = cd.Articulo
WHERE mt.Clave IN ('COMS.OI','COMS.EI')
  AND SubClave IN ('COMS.IMPNA','COMS.EIMPNA')
  --AND c.Estatus ='SINAFECTAR' --('CONCLUIDO','PENDIENTE')
UNION
ALL
SELECT c.id
		,''
		,c.Mov
		,c.MovID
		,''
		,c.Empresa
		,''
		,p.Nombre
		,COALESCE(p.Direccion,'')+' '+COALESCE(p.DireccionNumero,'')+' '+COALESCE(p.DireccionNumeroInt,'')
		,''
		,COALESCE(p.RFC,'')
		,''
		,''
		,0
		,0
		,0
		,0
		,1
		,cgp.Concepto
		,cgp.Acreedor
		,cgp.Importe	
		,COALESCE(cgp.Impuestos,0.0000)			
		,cgp.Moneda		
		,cgp.TipoCambio
		,cgp.Prorrateo
		,(cgp.Importe+cgp.Impuestos)*(cgp.TipoCambio)
		,cgp.FechaEmision
		,COALESCE(cgp.Referencia,'')
 FROM Compra c
 JOIN MovTipo mt ON mt.Modulo = 'COMS' AND mt.Mov = c.Mov
 LEFT JOIN CompraGastoDiverso cgp ON c.id=cgp.ID
 LEFT JOIN Prov	p ON p.Proveedor=cgp.Acreedor
WHERE mt.Clave IN ('COMS.OI','COMS.EI')
  AND SubClave IN ('COMS.IMPNA','COMS.EIMPNA')
  --AND c.Estatus ='SINAFECTAR' --('CONCLUIDO','PENDIENTE')
  AND cgp.ID IS NOT NULL
--ORDER BY C.ID
GO


