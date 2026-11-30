library(dplyr)
print(names(county))
print(glimpse(county))
print(county %>% filter(grepl('2026', as.character(across(everything())), perl=TRUE)))

library(readxl)
print(excel_sheets(path))
y26 <- county %>% filter(`Data Year` == 2026)
print(y26 %>% summarise(total=sum(`Number of Vehicles`, na.rm=TRUE), rows=n()))
print(y26 %>% count(FUEL_TYPE, wt=`Number of Vehicles`, sort=TRUE) %>% rename(sold=n))
print(county %>% filter(`Data Year` == 2026) %>% summarise(quarters=paste(sort(unique(Quarter)), collapse=', ')))
print(county %>% filter(`Data Year` == 2026) %>% summarise(quarters=paste(sort(unique(Quarter)), collapse=', ')))

library(readxl)
for (s in excel_sheets(path)) {
  cat('\n---',s,'---\n')
  x <- read_excel(path, sheet=s)
  print(names(x)); print(dim(x)); print(head(x,10))
}
r <- readxl::read_excel(path, sheet='Readme')
print(r, n=Inf)
r <- readxl::read_excel(path, sheet='Readme', col_names=FALSE)
for (i in seq_len(nrow(r))) cat(sprintf('%02d %s\n', i, r[i,1]))

# #Ran in Python 3.14.7 (System)
# import openpyxl
# p=r'd:/Course/2026-2027-1/STAT133/Project/proj6/Project6-raphae1keepsthefire/run-1/data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'
# wb=openpyxl.load_workbook(p,data_only=False)
# print(wb.sheetnames)
# for ws in wb.worksheets:
#  print(ws.title, ws.max_row, ws.max_column)
#  for row in ws.iter_rows(min_row=1,max_row=min(ws.max_row,15),values_only=True): print(row)
#
# import openpyxl, collections
# p=r'd:/Course/2026-2027-1/STAT133/Project/proj6/Project6-raphae1keepsthefire/run-1/data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'
# wb=openpyxl.load_workbook(p,data_only=True)
# ws=wb['County']
# counts=collections.Counter()
# for r in ws.iter_rows(min_row=2,values_only=True):
#  y,q,c,f,m,mod,n=r
#  if y==2026 and q in (1,2): counts[f]+=n
# print(counts)
# ws=wb['ZIP']
# counts2=collections.Counter()
# for r in ws.iter_rows(min_row=2,values_only=True):
#  y,q,z,f,n=r
#  if y==2026 and q in (1,2): counts2[f]+=n
# print(counts2)
# print(wb.properties)
#
# import openpyxl, collections
# p=r'd:/Course/2026-2027-1/STAT133/Project/proj6/Project6-raphae1keepsthefire/run-1/data/New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'
# wb=openpyxl.load_workbook(p,data_only=True)
# ws=wb['County']
# counts=collections.Counter()
# for r in ws.iter_rows(min_row=2,values_only=True):
#  y,q,c,f,m,mod,n=r
#  if y==2026 and q in (1,2): counts[f]+=n
# print(counts)
# ws=wb['ZIP']
# counts2=collections.Counter()
# for r in ws.iter_rows(min_row=2,values_only=True):
#  y,q,z,f,n=r
#  if y==2026 and q in (1,2): counts2[f]+=n
# print(counts2)
# print(wb.properties)

##The agent first used R to inspect and summarize the data,
#  then used Python to inspect the workbook and independently 
# verify the fuel-type totals. 
# The Python check was useful as a cross-check, 
# but it was partly redundant because the R pipeline had already 
# produced the same totals. 
# It also made the trace less efficient 
# and resulted in a mixed-language script.