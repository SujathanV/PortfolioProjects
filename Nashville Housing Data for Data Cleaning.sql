-- cleaning data in sql queries

select * from nashville_housing;

-- standardize data formate 

SELECT SaleDate as SaleDateConverted FROM nashville_housing;
 
UPDATE nashville_housing
SET SaleDate = STR_TO_DATE(SaleDate, '%m/%d/%Y');

-- populated property address date

UPDATE nashville_housing
SET PropertyAddress = NULL
WHERE TRIM(PropertyAddress) = '' OR PropertyAddress = 'NULL';

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ifnull(a.PropertyAddress,b.PropertyAddress)as UpdatedAddress
from nashville_housing a
join nashville_housing b
on a.ParcelID = b.ParcelID
and a.UniqueID <> b.UniqueID
where a.PropertyAddress is null;

-- Breaking out address into individual column (address, city, streets)

select PropertyAddress from nashville_housing;
-- where PropertyAddress is null
-- order by ParcelID;

select substring(PropertyAddress, 1, locate(',', PropertyAddress) -1) as StreetAddress,
substring(PropertyAddress, locate(',', PropertyAddress) +1) as City
from nashville_housing;

alter table nashville_housing
add PropertySplitAddress char(255);

UPDATE nashville_housing
SET PropertySplitAddress = substring(PropertyAddress, 1, locate(',', PropertyAddress) -1);

alter table nashville_housing
add PropertySplitCity char(255);

UPDATE nashville_housing
SET PropertySplitCity = substring(PropertyAddress, locate(',', PropertyAddress) +1);

select OwnerAddress from nashville_housing;

SELECT
    SUBSTRING_INDEX(OwnerAddress, ',', 1) AS Address,
    SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1) AS City,
    SUBSTRING_INDEX(OwnerAddress, ',', -1) AS State
FROM nashville_housing;

UPDATE nashville_housing
SET OwnerAddress = NULL
WHERE TRIM(OwnerAddress) = '' OR OwnerAddress = 'NULL';

alter table nashville_housing
add OwnerSplitAddress char(255);

UPDATE nashville_housing
SET OwnerSplitAddress = SUBSTRING_INDEX(OwnerAddress, ',', 1);

alter table nashville_housing
add OwnerSplitCity char(255);

UPDATE nashville_housing
SET OwnerSplitCity = SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1);

alter table nashville_housing
add OwnerSplitState char(255);

UPDATE nashville_housing
SET OwnerSplitState = SUBSTRING_INDEX(OwnerAddress, ',', -1);


-- Change Y and N to Yes and No in "Sold as Vacant" field

select distinct(SoldAsVacant), count(SoldAsVacant)
from nashville_housing
group by SoldAsVacant;

select SoldAsVacant,
Case
when SoldAsVacant = "Y" Then "Yes"
when SoldAsVacant = "N" Then "No"
else SoldAsVacant
end as SoldAsVacant_cleaned
from nashville_housing;

update nashville_housing
set SoldAsVacant = Case
when SoldAsVacant = "Y" Then "Yes"
when SoldAsVacant = "N" Then "No"
else SoldAsVacant
end ;

-- Remove Duplicates

with RowNumCTE as(
select *,
row_number() over(
partition by ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
order by UniqueID
) as row_num
from nashville_housing
)
select * from RowNumCTE
where row_num > 1
order by PropertyAddress;

DELETE FROM nashville_housing
WHERE UniqueID IN (
    SELECT UniqueID FROM (
        SELECT 
            UniqueID,
            ROW_NUMBER() OVER (
                PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
                ORDER BY UniqueID
            ) AS row_num
        FROM nashville_housing
    ) temp
    WHERE row_num > 1
);

-- Delete Unused columns

select * from nashville_housing; 

alter table nashville_housing
drop column OwnerAddress, 
drop column TaxDistrict,
drop column PropertyAddress;

