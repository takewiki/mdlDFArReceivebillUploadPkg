#' 清空临时表
#'
#' @param dms_token 第二个参数
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' arReceivebill_delete
arReceivebill_delete <- function(dms_token) {
  sql = paste0(" truncate table rds_erp_byd_src_t_ar_receivebill_list_input ")


  res = tsda::mysql_delete2(token = dms_token,sql_str = sql)

  return(res)

}


#' 更新list表和表头表体数据
#'
#' @param dms_token 第二个参数
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' arReceivebill_insert
arReceivebill_insert <- function(dms_token) {

  sql1 = paste0("
 INSERT OVERWRITE table rds_erp_byd_src_t_ar_receivebill_list_input
SELECT a.*
FROM rds_erp_byd_src_t_ar_receivebill_list_input a
LEFT JOIN rds_erp_byd_src_t_ar_receivebill_list b
  ON a.FPostDate = b.FPostDate
WHERE b.FPostDate IS NULL;")

  tsda::mysql_update2(token = dms_token,sql_str =sql1 )

  sql2 = paste0("     insert into rds_erp_byd_src_t_ar_receivebill_list
select ROW_NUMBER() OVER (ORDER BY FPostDate,FGLNumber )+ IFNULL((SELECT MAX(fid) FROM rds_erp_byd_src_t_ar_receivebill_list), 0) as FID ,
FGLNumber	,
FGLName	,
FCustomerNumber	,
FCustomerName	,
FPostDate	,
FJEType	,
FJE	,
FiscalYear	,
FAcctgPeriod	,
FSrcDate	,
LedgerId	,
FPrimitiveBillType	,
FOriginBillNo	,
FCompanyNumber	,
FCompanyName	,
FDebitAmt	,
FCreditAmt	,
FCompanyCurrencyBalance,
FTransactionCurrencyDebitAmount,
FTransactionCurrencyCreditAmount,
FTransactionCurrencyBalance
from rds_erp_byd_src_t_ar_receivebill_list_input
                ")
  tsda::mysql_update2(token = dms_token,sql_str =sql2)


  sql3 = paste0("
  insert into rds_erp_byd_src_t_ar_receivebill
SELECT
ROW_NUMBER() OVER (ORDER BY  FPostDate,FGLNumber)+IFNULL((SELECT MAX(fid) FROM rds_erp_byd_src_t_ar_receivebill), 0) as	FID	,
'' as FBILLNO,
FGLNumber, FGLName, FCustomerNumber,
FCustomerName, FPostDate, FJEType, FJE, FiscalYear,
FAcctgPeriod, FSrcDate, LedgerId, FPrimitiveBillType,
FOriginBillNo, FCompanyNumber, FCompanyName, FDebitAmt, FCreditAmt,
0	as	FIsDo,
''	as	FLogMessage,
now()	as	FUpdateTime,
0	as	FNeedUpdate
FROM rds_erp_byd_src_t_ar_receivebill_list_input
group by FGLNumber, FGLName, FCustomerNumber,
FCustomerName, FPostDate, FJEType, FJE, FiscalYear,
FAcctgPeriod, FSrcDate, LedgerId, FPrimitiveBillType,
FOriginBillNo, FCompanyNumber, FCompanyName, FDebitAmt, FCreditAmt
                ")
  tsda::mysql_update2(token = dms_token,sql_str =sql3)

  sql4 = paste0(" insert into rds_erp_byd_src_t_ar_receivebillentry
select
ROW_NUMBER() OVER (ORDER BY FPostDate,FGLNumber)+IFNULL((SELECT MAX(fentryid) FROM rds_erp_byd_src_t_ar_receivebillentry), 0) as fentryid,
'' as FBILLNO,
0 as fseq,
FGLNumber	,
FGLName	,
FCustomerNumber	,
FCustomerName	,
FPostDate	,
FJEType	,
FJE	,
FiscalYear	,
FAcctgPeriod	,
FSrcDate	,
LedgerId	,
FPrimitiveBillType	,
FOriginBillNo	,
FCompanyNumber	,
FCompanyName	,
NULLIF(REPLACE(REPLACE(SUBSTRING_INDEX(FDebitAmt, ' ', 1), '#', ''), ',', ''), '') AS FDebitAmt,
NULLIF(REPLACE(REPLACE(SUBSTRING_INDEX(FCreditAmt, ' ', 1), '#', ''), ',', ''), '') AS FCreditAmt,
SUBSTRING_INDEX(isnull(FDebitAmt), ' ', -1) as FDebitCURRENCY,
SUBSTRING_INDEX(isnull(FCreditAmt), ' ', -1) as FCreditCURRENCY,
FCompanyCurrencyBalance,
FTransactionCurrencyDebitAmount,
FTransactionCurrencyCreditAmount,
FTransactionCurrencyBalance,
''	as	FSrcBillName	,
''	as	FSrcBillNo	,
0	as	FSrcSeq	,
0	as	FIsDo	,
''	as	FLogMessage	,
now()	as	FUpdateTime	,
0	as	FNeedUpdate
from rds_erp_byd_src_t_ar_receivebill_list_input")
  tsda::mysql_update2(token = dms_token,sql_str =sql4)

  sql5 = paste0("TRUNCATE TABLE rds_erp_byd_src_t_ar_receivebill_list_input;")


  res = tsda::mysql_update2(token = dms_token,sql_str =sql5 )
  return(res)

}



#' 查询list表
#'
#' @param dms_token 第二个参数
#' @param FStartDate
#' @param FEndDate
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' arReceivebill_select
arReceivebill_select <- function(dms_token,FStartDate,FEndDate) {
  sql = paste0("
select FGLNumber	as	总账科目编码	,
FGLName	as	总账科目名称	,
FCustomerNumber	as	客户编码	,
FCustomerName	as	客户名称	,
FPostDate	as	过账日期	,
FJEType	as	日记账分录类型	,
FJE	as	日记账分录	,
FiscalYear	as	会计年度	,
FAcctgPeriod	as	会计期间	,
FSrcDate	as	原始单据日期	,
LedgerId	as	账套	,
FPrimitiveBillType	as	原始单据类型	,
FOriginBillNo	as	原始单据编号	,
FCompanyNumber	as	公司编码	,
FCompanyName	as	公司名称	,
FDebitAmt	as	公司货币借方金额	,
FCreditAmt	as	公司货币贷方金额	,
FCompanyCurrencyBalance as 公司货币余额,
FTransactionCurrencyDebitAmount as 交易货币借方金额,
FTransactionCurrencyCreditAmount as 交易货币贷方金额,
FTransactionCurrencyBalance as 交易货币余额
from rds_erp_byd_src_t_ar_receivebill_list
WHERE cast(FPostDate as date) >= '",FStartDate,"' AND cast(FPostDate as date)  <= '",FEndDate,"';


               ")


  res = tsda::mysql_select2(token = dms_token,sql =sql )
  return(res)

}
