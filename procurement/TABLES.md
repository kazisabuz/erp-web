# Procurement tables rebuilt from the Oracle forms

There was no table script, so each table was rebuilt from the forms that use it: every database item of the
block became a column with the form's data type (text / number / date) and length; columns used only in the
trigger and report SQL were added too. All 59 report queries were test-compiled against these tables: none
refers to a missing column.

Links between tables (as the Oracle forms joined them):
- PR_REG_DTL.REG_DTL_ID -> PR_REP_MST.REG_MST_ID (requisition / purchase / L/C lines)
- WORK_OREDER_COND.REG_DTL_ID -> PR_REP_MST.REG_MST_ID (work order conditions)
- RCP_PLANING_DTL.TRAN_DTL_ID -> RCP_PLANING_MST.TRAN_MST_ID (procurement planning lines)
- PR_REP_MST.TRAN_TYPE: RG requisition, PUR purchase / work order, BOK booking, LC L/C

Also: PR_BANK (procurement bank list, kept apart from the head office BANK) and 13 new ST_SUPPLIER columns
(category, fax, managing director, key person, country, scope, price / quality / delivery evaluation).

## PR_REP_MST  (Bookin_sp_item.fmb, LC_sp_item.fmb, PEND_DOCS_ENTRY.fmb, PROCURMENT.fmb, Re_ed_fr.fmb, Re_md_fr.fmb, Req_final.fmb, Req_mg_fr.fmb, Req_sp_item.fmb, ex_pur_sp_item.fmb, nor_sp_item.fmb, pur_sp_item.fmb)
- REG_MST_ID: number
- REG_NO: char
- REG_DATE: date
- REG_DEPT: char(50)
- REQ_PERSON: char(50)
- REMARKS: char(200)
- STORE_MGR: char(100)
- ED_EV: char(100)
- MD_EV: char(100)
- STORE_MGR_COMM: char(100)
- ED_EV_COMM: char(100)
- MD_EV_COMM: char(100)
- REQ_TYPE: char(20)
- SYPPLYER_CODE: number
- SYPPLYER_NAME: char(300)
- WORK_OR_DATE: date
- ED_DATE: date
- LC_SEND: date
- PI_NUMBER: char(50)
- PI_DATE: date
- NEGO_STATUS: char(10)
- LC_NUMBER: char(30)
- LC_DATE: date
- BANK_CODE: char(10)
- SHIPMENT_DATE: date
- SHIPPED_ON: date
- LC_VALUE: number
- ARRIVE_DATE: date
- FILE_NO: number
- ETA_SHIP_DATE: date
- ETA_LC_DATE: date
- COMMENTS: char(100)
- TRAN_TYPE: char(10)
- BANK_NAME: char(200)
- PAY_DATE: date
- SEN_PEDING: char(100)
- CLAIM_STATUS: char(200)
- PUR_DATE: date
- ORD_NO: char(100)
- SUBJECT: char(200)
- DISCOUNT: number
- TOTAL_DISCT: number
- GRAND_TOTAL: number
- ATTENTION: char(100)

## PR_REG_DTL  (Bookin_sp_item.fmb, LC_sp_item.fmb, PEND_DOCS_ENTRY.fmb, PROCURMENT.fmb, Re_ed_fr.fmb, Re_md_fr.fmb, Req_final.fmb, Req_mg_fr.fmb, Req_sp_item.fmb, ex_pur_sp_item.fmb, nor_sp_item.fmb, pur_sp_item.fmb)
- REG_DTL_ID: number
- GROUP_GROUP_ID: number
- GROUP_NAME: char(50)
- ITEM_ITEM_ID: number
- ITEM_NAME: char(200)
- ITEM_DTL: char(300)
- MT_QTY: number
- QNTY: number
- PUR_QNTY: number
- LBS_QTY: number
- UNIT: char(20)
- UNIT_PRICE: number
- TOTAL: number
- GR_TOTAL: number
- STATUS: char(4)
- BRAND_NAME: char(500)
- CUT_ORIJIN: char(500)
- SUB_TOTAL: number
- STOCK: number
- ITEM_N: char(100)
- UNIT_ID: number
- REQ_DATE: date
- SL_NO: char

## WORK_OREDER_COND  (pur_sp_item.fmb)
- REG_DTL_ID: number
- SL_NO: number
- CONDITOIN: char(500)
- COND_STATE: char(2)

## RCP_PLANING_MST  (RCP_PLANING.fmb)
- TRAN_MST_ID: number
- RCP_ID: number
- TRAN_DATE: date
- WAST_QTY: number
- DAYIN_QTY: number
- REMARKS: char(500)
- TOTAL_QTY: number
- FROM_DATE: date
- TO_DATE: date
- AVG_PRICE: number

## RCP_PLANING_DTL  (RCP_PLANING.fmb)
- TRAN_DTL_ID: number
- GROUP_CODE: number
- GROUP_NAME: char
- ITEM_ID: number
- ITEM_NAME: char
- SUPP_ID: number
- LC_NUMBER: char
- SUPP_NAME: char
- QTY_MT: number
- COLOR_QTY: number
- USES_PER: number
- PRICE: number
- SUM_MT_QTY: number
- TOT_LBS: number
- TOTAL_AMNT: number

## SUPP_CATAGORY  (SUPPLIER_CATA.fmb)
- CATAGORY_CODE: number
- CATAGORY_NAME: char(20)

## SUPP_BILL  (BILL_INFO.fmb)
- TRAN_DATE: date
- BILL_ID: char
- SUB_DATE: date
- BILL_AMNT: number
- SUPP_ID: number
- SUPP_NAME: char(200)

## COND_ENTRY  (CONDITION.fmb)
- COND_CODE: number
- COND_NAME: char(500)

## ROW_COTTON_GROUP  (trigger SQL)
- GROUP_NAME: char
- GROUP_CODE: number
