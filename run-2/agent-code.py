import pandas as pd
path = r'data\New_ZEV_Sales_Last_updated_07-17-2026_ada.xlsx'
xl = pd.ExcelFile(path)
print(xl.sheet_names)
for sheet in xl.sheet_names:
    df = pd.read_excel(path, sheet_name=sheet)
    print('\nSHEET:', sheet, 'shape:', df.shape)
    print(df.head(8).to_string(index=False))
    print('\ncolumns:', df.columns.tolist())

county = pd.read_excel(path, sheet_name='County')
readme = pd.read_excel(path, sheet_name='Readme', header=None)
print('README CELLS:')
for i, v in enumerate(readme.iloc[:, 0].dropna(), 1): print(f'{i}: {v}')
print('\nCounty distinct dimensions:')
for col in county.columns[:-1]: print(col, sorted(county[col].dropna().unique())[:30], 'distinct=', county[col].nunique())
print('\n2026 quarters:', sorted(county.loc[county['Data Year'].eq(2026), 'Quarter'].unique()))
ytd = county[county['Data Year'].eq(2026)]
print('\nYTD grouped by fuel:')
print(ytd.groupby('FUEL_TYPE')['Number of Vehicles'].sum().to_string())
print('Total:', ytd['Number of Vehicles'].sum(), 'rows:', len(ytd))
key=['Data Year','Quarter','COUNTY','FUEL_TYPE','MAKE','MODEL']
print('Duplicate dimension keys:', county.duplicated(key).sum())
print('Count values positive/integer:', (county['Number of Vehicles'].gt(0)).all(), (county['Number of Vehicles'] % 1 == 0).all())
print('\n2026 quarter totals:', ytd.groupby('Quarter')['Number of Vehicles'].sum().to_dict())
print('\n2026 county count:', ytd['COUNTY'].nunique(), 'fuel types:', ytd['FUEL_TYPE'].unique())

print('2026 quarters:', sorted(county.loc[county['Data Year'].eq(2026), 'Quarter'].unique()))
ytd = county[county['Data Year'].eq(2026)]
print('\nYTD by fuel:')
print(ytd.groupby('FUEL_TYPE')['Number of Vehicles'].sum().sort_index().to_string())
print('Total:', int(ytd['Number of Vehicles'].sum()), 'rows:', len(ytd))
key=['Data Year','Quarter','COUNTY','FUEL_TYPE','MAKE','MODEL']
print('Duplicate dimension keys:', int(county.duplicated(key).sum()))
print('All counts positive and integer:', bool(county['Number of Vehicles'].gt(0).all()), bool((county['Number of Vehicles'] % 1 == 0).all()))
print('Quarter totals:', ytd.groupby('Quarter')['Number of Vehicles'].sum().to_dict())
print('County count:', ytd['COUNTY'].nunique(), 'fuel types:', ytd['FUEL_TYPE'].unique().tolist())
print('2026 sample rows:')
print(ytd.head(10).to_string(index=False))

