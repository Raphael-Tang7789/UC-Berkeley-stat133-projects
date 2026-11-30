import pandas as pd
from pathlib import Path
p = Path('data/state_g24_sov_data_by_g24_srprec.csv')
df = pd.read_csv(p, nrows=5)
print('columns:', df.columns.tolist())
print('sample:')
print(df.to_string(index=False))
print('bytes:', p.stat().st_size)

import pandas as pd
from pathlib import Path
p = Path('data/state_g24_sov_data_by_g24_srprec.csv')
df = pd.read_csv(p)
cng = [c for c in df.columns if c.startswith('CNG')]
print('shape:', df.shape)
print('missing by field:', df[['CDDIST', 'SRPREC'] + cng].isna().sum().to_dict())
print('districts:', sorted(df.CDDIST.dropna().unique().tolist()))
print('precinct distinct:', df.SRPREC.nunique(), 'duplicate SRPREC_KEY:', df.SRPREC_KEY.duplicated().sum())
print('CDDIST rows:')
print(df.groupby('CDDIST', dropna=False).size().to_string())
print('Congress votes grouped sums:')
print(df.groupby('CDDIST')[cng].sum().to_string())
print('nonzero counts:')
print((df[cng] != 0).sum().to_string())
print('dtypes:', df[['CDDIST'] + cng].dtypes.to_dict())

import pandas as pd
from pathlib import Path
p = Path('data/state_g24_sov_data_by_g24_srprec.csv')
df = pd.read_csv(p)
cng = [c for c in df.columns if c.startswith('CNG')]
print('shape:', df.shape)
print('missing by field:', df[['CDDIST', 'SRPREC'] + cng].isna().sum().to_dict())
print('districts:', sorted(df.CDDIST.dropna().unique().tolist()))
print('precinct distinct:', df.SRPREC.nunique(), 'duplicate SRPREC_KEY:', df.SRPREC_KEY.duplicated().sum())
print('CDDIST rows:')
print(df.groupby('CDDIST', dropna=False).size().to_string())
print('Congress votes grouped sums:')
print(df.groupby('CDDIST')[cng].sum().to_string())
print('nonzero counts:')
print((df[cng] != 0).sum().to_string())
print('dtypes:', df[['CDDIST'] + cng].dtypes.to_dict())

import pandas as pd
p='data/state_g24_sov_data_by_g24_srprec.csv'
df=pd.read_csv(p)
print(df[['COUNTY','FIPS','SRPREC','CDDIST','CNGDEM01','CNGDEM02','CNGIND01','CNGREP01','CNGREP02']].tail(8).to_string(index=False))
print('geo type:',df.GEO_TYPE.value_counts(dropna=False).to_dict(),'election:',df.ELECTION.value_counts(dropna=False).to_dict())
print('candidate slots nonzero district counts:')
for col in [c for c in df.columns if c.startswith('CNG')]:
 print(col, df.loc[df[col].gt(0), 'CDDIST'].nunique(), sorted(df.loc[df[col].gt(0),'CDDIST'].unique().tolist()))

 import pandas as pd
p='data/state_g24_sov_data_by_g24_srprec.csv'
df=pd.read_csv(p, low_memory=False)
cng=[c for c in df.columns if c.startswith('CNG')]
print('dtypes:',df[['CDDIST']+cng].dtypes.astype(str).to_dict())
print('district 0:')
print(df.loc[df.CDDIST.eq(0), ['COUNTY','FIPS','SRPREC','SRPREC_KEY','CDDIST']+cng].to_string(index=False))
print('aggregated CNG columns (numeric coercion):')
for col in cng:
 vals=pd.to_numeric(df[col],errors='coerce')
 print(col,'bad=',int(vals.isna().sum()),'total=',int(vals.fillna(0).sum()),'districts nonzero=',int(vals.groupby(df.CDDIST).sum().gt(0).sum()))
print('district-level nonzero candidate slots:')
agg=df.assign(**{c:pd.to_numeric(df[c],errors='coerce').fillna(0) for c in cng}).groupby('CDDIST')[cng].sum()
print(agg.loc[agg.index.ne(0)].to_string())

import pandas as pd
p='data/state_g24_sov_data_by_g24_srprec.csv'; df=pd.read_csv(p, low_memory=False)
cng=[c for c in df.columns if c.startswith('CNG')]
for c in cng:
 x=df[c].astype(str)
 bad=x[pd.to_numeric(x,errors='coerce').isna()].value_counts(dropna=False)
 print(c, bad.head(10).to_dict())
print('all missing rows:',df[cng].isna().sum().to_dict())
print('aggregate district slots:')
for c in cng:
 s=pd.to_numeric(df[c],errors='coerce').fillna(0).groupby(df.CDDIST).sum()
 print(c, {int(k):int(v) for k,v in s.items() if k != 0 and v != 0})
print('sentinel records:',df.loc[df.SRPREC.astype(str).str.strip().eq('99999'), ['COUNTY','FIPS','SRPREC','CDDIST']+cng].to_string(index=False))

import pandas as pd
p='data/state_g24_sov_data_by_g24_srprec.csv'; df=pd.read_csv(p,low_memory=False)
cng=[c for c in df.columns if c.startswith('CNG')]
mask=df.CNGDEM01.eq('***')
print('star rows',int(mask.sum()),'counties',df.loc[mask,'COUNTY'].value_counts(dropna=False).sort_index().to_dict())
cols=['COUNTY','FIPS','SRPREC','SRPREC_KEY','CDDIST','TOTVOTE','TOTREG']+cng
print(df.loc[mask,cols].head(15).to_string(index=False))
print('other fields stars by column:')
print(df.astype(str).eq('***').sum().loc[lambda s:s.gt(0)].to_dict())
print('missing precinct row flags:',df.loc[mask,'SRPREC'].astype(str).value_counts().head(15).to_dict())
print('county-level counts and star proportions:')
print(df.assign(star=mask).groupby(['COUNTY','FIPS']).agg(rows=('star','size'),star=('star','sum'),districts=('CDDIST','nunique')).loc[lambda x:x.star.gt(0)].to_string())

import pandas as pd
p='data/state_g24_sov_data_by_g24_srprec.csv'; df=pd.read_csv(p,low_memory=False)
m=df.CNGDEM01.eq('***')
for col in ['TOTVOTE','TOTREG','PRCVOTE','ABSVOTE','USPDEM01','USPREP01']:
 print(col, df.loc[m,col].describe().to_dict(), 'max',df.loc[m,col].max(),'min',df.loc[m,col].min())
print('nonstar rows with low TOTVOTE:',int((~m & df.TOTVOTE.le(10)).sum()))
print('star rows total votes distribution:',df.loc[m,'TOTVOTE'].value_counts().sort_index().head(30).to_dict())
print('district suppressed counts:',df.loc[m].groupby('CDDIST').size().to_dict())

##I’m creating a district-level, candidate-slot table from the `CNG*` columns. The source masks votes in low-turnout precincts as `***`, so I’ll preserve that uncertainty in a suppression-count column rather than treating those votes as zero.
import pandas as pd
from pathlib import Path

source = Path('data/state_g24_sov_data_by_g24_srprec.csv')
output = Path('data/ca_2024_us_house_votes_by_district.csv')
raw = pd.read_csv(source, low_memory=False)

vote_cols = [c for c in raw.columns if c.startswith('CNG')]
# District 0 is a non-congressional placeholder. "***" marks suppressed precinct returns.
precincts = raw.loc[raw['CDDIST'].between(1, 52), ['CDDIST', *vote_cols]].copy()
for col in vote_cols:
    precincts[col] = pd.to_numeric(precincts[col], errors='coerce')

suppressed = precincts[vote_cols].isna().any(axis=1)
suppressed_by_district = suppressed.groupby(precincts['CDDIST']).sum().astype(int)
district_votes = precincts.groupby('CDDIST')[vote_cols].sum(min_count=1)

long = district_votes.rename_axis('congressional_district').reset_index().melt(
    id_vars='congressional_district', var_name='candidate_code', value_name='reported_votes'
)
long = long.loc[long['reported_votes'].gt(0)].copy()
long['party'] = long['candidate_code'].str.extract(r'^CNG([A-Z]+)')[0]
long['candidate_slot'] = long['candidate_code'].str.extract(r'(\d+)$')[0].astype(int)
long['suppressed_precincts'] = long['congressional_district'].map(suppressed_by_district).astype(int)
long = long[['congressional_district', 'candidate_code', 'party', 'candidate_slot', 'reported_votes', 'suppressed_precincts']]
long['reported_votes'] = long['reported_votes'].astype('int64')
long = long.sort_values(['congressional_district', 'candidate_code']).reset_index(drop=True)
long.to_csv(output, index=False)

check = pd.read_csv(output)
assert check['congressional_district'].nunique() == 52
assert check['congressional_district'].min() == 1 and check['congressional_district'].max() == 52
assert not check.duplicated(['congressional_district', 'candidate_code']).any()
assert check['reported_votes'].gt(0).all()
print(f'Wrote {output}: {len(check)} candidate-district rows across {check.congressional_district.nunique()} districts.')
print(f'Source precincts suppressed: {int(suppressed.sum())}; rows retained in district table exclude CDDIST=0.')
print('Candidate slots:', check['candidate_code'].value_counts().sort_index().to_dict())
print('Districts with suppressed precincts:', int(suppressed_by_district.gt(0).sum()))
print(check.head(10).to_string(index=False))
#Created `data/ca_2024_us_house_votes_by_district.csv` with 104 candidate-slot vote totals across California’s 52 congressional districts. It includes district, candidate code, party, slot, and reported votes; the `CDDIST=0` placeholder is excluded.

#The source masks votes in 1,974 low-turnout precincts as `***`. Those values were left out of the sums, not treated as zero; `suppressed_precincts` indicates how many masked precincts affect each district’s reported totals. The output was checked for all 52 districts and duplicate district-candidate rows.