{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE FlexibleInstances #-}
module Database.Operations where

import Database.MySQL.Simple
import Database.MySQL.Simple.QueryResults
import Database.MySQL.Simple.QueryParams
import Database.Model
import Database.Schema
import Data.Text (Text)
import qualified Data.Text as T
import Data.Time (Day, UTCTime, getCurrentTime, utctDay)
import Control.Monad (mapM_)
import Data.Proxy (Proxy(..))
import Data.Int (Int64)

-- Type class for entities that can be stored and retrieved
class Storable a where
    insertQuery :: a -> Query
    insertParams :: (QueryParams q) => a -> [q]
    selectQuery :: Proxy a -> Query
    selectByIdQuery :: Proxy a -> Query
    fromRow :: a -> a  -- Not used, kept for compatibility
    toRow :: (QueryParams q) => a -> [q]
    getId :: a -> Maybe Int
    setId :: a -> Int -> a

-- Type class for entities that can be searched
class Searchable a where
    searchQuery :: Text -> Query
    searchParams :: (QueryParams q) => Text -> [q]

-- Type class for entities that can be updated
class Updatable a where
    updateQuery :: Proxy a -> Query
    updateParams :: (QueryParams q) => a -> [q]

-- Helper function to execute query and get tuple results, then convert to our types
executeSelect :: (QueryResults b, QueryParams q) => Connection -> Query -> [q] -> (b -> a) -> IO [a]
executeSelect conn qry params convert = do
    tuples <- query conn qry params
    return $ map convert tuples

-- Helper function to execute insert/update/delete
executeAction :: (QueryParams q) => Connection -> Query -> [q] -> IO Int64
executeAction conn qry params = execute conn qry params

-- Conversion functions from tuples to our types
tupleToDepartment :: (Int, Text, Text) -> Department
tupleToDepartment (id, name, code) = Department (Just id) name code

tupleToResource :: (Int, Text, Maybe Int, Maybe Text, Maybe Int, Maybe Text, Maybe Day, Maybe Int, Maybe Text) -> Resource
tupleToResource (id, name, authId, annot, typeId, purpose, openDate, period, conds) =
    Resource (Just id) name authId annot typeId purpose openDate period conds

tupleToAuthor :: (Int, Text, Maybe Text, Maybe Int) -> Author
tupleToAuthor (id, name, email, deptId) = Author (Just id) name email deptId

tupleToResourceType :: (Int, Text, Maybe Text) -> ResourceType
tupleToResourceType (id, name, desc) = ResourceType (Just id) name desc

tupleToUser :: (Int, Text, Text, Text, Maybe Int) -> User
tupleToUser (id, name, email, role, deptId) = User (Just id) name email role deptId

tupleToNetworkAddress :: (Int, Int, Text, Text, Bool) -> NetworkAddress
tupleToNetworkAddress (id, resId, url, proto, isPrim) = NetworkAddress (Just id) resId url proto isPrim

tupleToResourceUser :: (Int, Int, Int, Day, Text, Maybe Text) -> ResourceUser
tupleToResourceUser (id, resId, userId, granted, level, notes) = ResourceUser (Just id) resId userId granted level notes

tupleToUsageStatistic :: (Int, Int, Maybe Int, UTCTime, Int, Text, Maybe Text) -> UsageStatistic
tupleToUsageStatistic (id, resId, userId, accDate, dur, actType, ipAddr) = UsageStatistic (Just id) resId userId accDate dur actType ipAddr

-- Instance for Department
instance Storable Department where
    insertQuery = const "INSERT INTO departments (name, code) VALUES (?, ?)"
    insertParams dept = [toField (deptName dept), toField (deptCode dept)]
    selectQuery _ = "SELECT id, name, code FROM departments"
    selectByIdQuery _ = "SELECT id, name, code FROM departments WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow dept = [toField (deptName dept), toField (deptCode dept)]
    getId = deptId
    setId dept id = dept { deptId = Just id }

instance Searchable Department where
    searchQuery _ = "SELECT id, name, code FROM departments WHERE name LIKE ? OR code LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%", toField $ "%" <> term <> "%"]

instance Updatable Department where
    updateQuery _ = "UPDATE departments SET name = ?, code = ? WHERE id = ?"
    updateParams dept = [toField (deptName dept), toField (deptCode dept), toField (deptId dept)]

-- Instance for Resource
instance Storable Resource where
    insertQuery = const "INSERT INTO resources (name, author_id, annotation, type_id, purpose, open_date, usage_period_days, conditions) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
    insertParams res = 
        [ toField (resourceName res)
        , toField (resourceAuthorId res)
        , toField (resourceAnnotation res)
        , toField (resourceTypeId res)
        , toField (resourcePurpose res)
        , toField (resourceOpenDate res)
        , toField (resourceUsagePeriod res)
        , toField (resourceConditions res)
        ]
    selectQuery _ = "SELECT id, name, author_id, annotation, type_id, purpose, open_date, usage_period_days, conditions FROM resources"
    selectByIdQuery _ = "SELECT id, name, author_id, annotation, type_id, purpose, open_date, usage_period_days, conditions FROM resources WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow res = insertParams res
    getId = resourceId
    setId res id = res { resourceId = Just id }

instance Searchable Resource where
    searchQuery _ = "SELECT id, name, author_id, annotation, type_id, purpose, open_date, usage_period_days, conditions FROM resources WHERE MATCH(name, annotation, purpose) AGAINST (? IN NATURAL LANGUAGE MODE) OR name LIKE ?"
    searchParams term = [toField term, toField $ "%" <> term <> "%"]

instance Updatable Resource where
    updateQuery _ = "UPDATE resources SET name = ?, author_id = ?, annotation = ?, type_id = ?, purpose = ?, open_date = ?, usage_period_days = ?, conditions = ? WHERE id = ?"
    updateParams res = 
        [ toField (resourceName res)
        , toField (resourceAuthorId res)
        , toField (resourceAnnotation res)
        , toField (resourceTypeId res)
        , toField (resourcePurpose res)
        , toField (resourceOpenDate res)
        , toField (resourceUsagePeriod res)
        , toField (resourceConditions res)
        , toField (resourceId res)
        ]

-- Instance for Author
instance Storable Author where
    insertQuery = const "INSERT INTO authors (name, email, department_id) VALUES (?, ?, ?)"
    insertParams auth = [toField (authorName auth), toField (authorEmail auth), toField (authorDeptId auth)]
    selectQuery _ = "SELECT id, name, email, department_id FROM authors"
    selectByIdQuery _ = "SELECT id, name, email, department_id FROM authors WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow auth = insertParams auth
    getId = authorId
    setId auth id = auth { authorId = Just id }

instance Searchable Author where
    searchQuery _ = "SELECT id, name, email, department_id FROM authors WHERE name LIKE ? OR email LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%", toField $ "%" <> term <> "%"]

instance Updatable Author where
    updateQuery _ = "UPDATE authors SET name = ?, email = ?, department_id = ? WHERE id = ?"
    updateParams auth = [toField (authorName auth), toField (authorEmail auth), toField (authorDeptId auth), toField (authorId auth)]

-- Instance for ResourceType
instance Storable ResourceType where
    insertQuery = const "INSERT INTO resource_types (name, description) VALUES (?, ?)"
    insertParams rt = [toField (typeName rt), toField (typeDescription rt)]
    selectQuery _ = "SELECT id, name, description FROM resource_types"
    selectByIdQuery _ = "SELECT id, name, description FROM resource_types WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow rt = insertParams rt
    getId = typeId
    setId rt id = rt { typeId = Just id }

instance Searchable ResourceType where
    searchQuery _ = "SELECT id, name, description FROM resource_types WHERE name LIKE ? OR description LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%", toField $ "%" <> term <> "%"]

instance Updatable ResourceType where
    updateQuery _ = "UPDATE resource_types SET name = ?, description = ? WHERE id = ?"
    updateParams rt = [toField (typeName rt), toField (typeDescription rt), toField (typeId rt)]

-- Instance for User
instance Storable User where
    insertQuery = const "INSERT INTO users (name, email, role, department_id) VALUES (?, ?, ?, ?)"
    insertParams u = [toField (userName u), toField (userEmail u), toField (userRole u), toField (userDeptId u)]
    selectQuery _ = "SELECT id, name, email, role, department_id FROM users"
    selectByIdQuery _ = "SELECT id, name, email, role, department_id FROM users WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow u = insertParams u
    getId = userId
    setId u id = u { userId = Just id }

instance Searchable User where
    searchQuery _ = "SELECT id, name, email, role, department_id FROM users WHERE name LIKE ? OR email LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%", toField $ "%" <> term <> "%"]

instance Updatable User where
    updateQuery _ = "UPDATE users SET name = ?, email = ?, role = ?, department_id = ? WHERE id = ?"
    updateParams u = [toField (userName u), toField (userEmail u), toField (userRole u), toField (userDeptId u), toField (userId u)]

-- Instance for NetworkAddress
instance Storable NetworkAddress where
    insertQuery = const "INSERT INTO network_addresses (resource_id, url, protocol, is_primary) VALUES (?, ?, ?, ?)"
    insertParams addr = [toField (addrResourceId addr), toField (addrUrl addr), toField (addrProtocol addr), toField (addrIsPrimary addr)]
    selectQuery _ = "SELECT id, resource_id, url, protocol, is_primary FROM network_addresses"
    selectByIdQuery _ = "SELECT id, resource_id, url, protocol, is_primary FROM network_addresses WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow addr = insertParams addr
    getId = addrId
    setId addr id = addr { addrId = Just id }

instance Searchable NetworkAddress where
    searchQuery _ = "SELECT id, resource_id, url, protocol, is_primary FROM network_addresses WHERE url LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%"]

instance Updatable NetworkAddress where
    updateQuery _ = "UPDATE network_addresses SET resource_id = ?, url = ?, protocol = ?, is_primary = ? WHERE id = ?"
    updateParams addr = [toField (addrResourceId addr), toField (addrUrl addr), toField (addrProtocol addr), toField (addrIsPrimary addr), toField (addrId addr)]

-- Instance for ResourceUser
instance Storable ResourceUser where
    insertQuery = const "INSERT INTO resource_users (resource_id, user_id, access_granted_date, access_level, notes) VALUES (?, ?, ?, ?, ?)"
    insertParams ru = [toField (ruResourceId ru), toField (ruUserId ru), toField (ruAccessGrantedDate ru), toField (ruAccessLevel ru), toField (ruNotes ru)]
    selectQuery _ = "SELECT id, resource_id, user_id, access_granted_date, access_level, notes FROM resource_users"
    selectByIdQuery _ = "SELECT id, resource_id, user_id, access_granted_date, access_level, notes FROM resource_users WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow ru = insertParams ru
    getId = ruId
    setId ru id = ru { ruId = Just id }

instance Searchable ResourceUser where
    searchQuery _ = "SELECT id, resource_id, user_id, access_granted_date, access_level, notes FROM resource_users WHERE access_level LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%"]

instance Updatable ResourceUser where
    updateQuery _ = "UPDATE resource_users SET resource_id = ?, user_id = ?, access_granted_date = ?, access_level = ?, notes = ? WHERE id = ?"
    updateParams ru = [toField (ruResourceId ru), toField (ruUserId ru), toField (ruAccessGrantedDate ru), toField (ruAccessLevel ru), toField (ruNotes ru), toField (ruId ru)]

-- Instance for UsageStatistic
instance Storable UsageStatistic where
    insertQuery = const "INSERT INTO usage_statistics (resource_id, user_id, access_date, duration_minutes, action_type, ip_address) VALUES (?, ?, ?, ?, ?, ?)"
    insertParams stat = [toField (statResourceId stat), toField (statUserId stat), toField (statAccessDate stat), toField (statDurationMinutes stat), toField (statActionType stat), toField (statIpAddress stat)]
    selectQuery _ = "SELECT id, resource_id, user_id, access_date, duration_minutes, action_type, ip_address FROM usage_statistics"
    selectByIdQuery _ = "SELECT id, resource_id, user_id, access_date, duration_minutes, action_type, ip_address FROM usage_statistics WHERE id = ?"
    fromRow _ = error "fromRow not used - QueryResults instance handles conversion"
    toRow stat = insertParams stat
    getId = statId
    setId stat id = stat { statId = Just id }

instance Searchable UsageStatistic where
    searchQuery _ = "SELECT id, resource_id, user_id, access_date, duration_minutes, action_type, ip_address FROM usage_statistics WHERE action_type LIKE ?"
    searchParams term = [toField $ "%" <> term <> "%"]

instance Updatable UsageStatistic where
    updateQuery _ = "UPDATE usage_statistics SET resource_id = ?, user_id = ?, access_date = ?, duration_minutes = ?, action_type = ?, ip_address = ? WHERE id = ?"
    updateParams stat = [toField (statResourceId stat), toField (statUserId stat), toField (statAccessDate stat), toField (statDurationMinutes stat), toField (statActionType stat), toField (statIpAddress stat), toField (statId stat)]

-- Generic CRUD operations using type classes
insert :: (Storable a) => Connection -> a -> IO Int64
insert conn entity = do
    executeAction conn (insertQuery entity) (insertParams entity)

-- Specialized selectAll for each type
selectAll :: (QueryResults b) => Connection -> Query -> (b -> a) -> IO [a]
selectAll conn qry convert = executeSelect conn qry [] convert

selectById :: (QueryResults b) => Connection -> Query -> Int -> (b -> a) -> IO [a]
selectById conn qry id convert = executeSelect conn qry [toField id] convert

search :: (QueryResults b, QueryParams q) => Connection -> Text -> Query -> [q] -> (b -> a) -> IO [a]
search conn term qry params convert = executeSelect conn qry params convert

update :: (Updatable a, Storable a) => Connection -> a -> IO Int64
update conn entity = do
    -- updateQuery is accessed via the type class, we use Proxy to get the type
    let qry = updateQuery (Proxy :: Proxy a)
    executeAction conn qry (updateParams entity)

deleteById :: Connection -> Query -> Int -> IO Int64
deleteById conn qry id = do
    executeAction conn qry [toField id]

-- Convenience functions that use the conversion functions
selectAllDepartments :: Connection -> IO [Department]
selectAllDepartments conn = selectAll conn (selectQuery (Proxy :: Proxy Department)) tupleToDepartment

selectAllResources :: Connection -> IO [Resource]
selectAllResources conn = selectAll conn (selectQuery (Proxy :: Proxy Resource)) tupleToResource

selectAllAuthors :: Connection -> IO [Author]
selectAllAuthors conn = selectAll conn (selectQuery (Proxy :: Proxy Author)) tupleToAuthor

selectAllUsers :: Connection -> IO [User]
selectAllUsers conn = selectAll conn (selectQuery (Proxy :: Proxy User)) tupleToUser

selectAllUsageStatistics :: Connection -> IO [UsageStatistic]
selectAllUsageStatistics conn = selectAll conn (selectQuery (Proxy :: Proxy UsageStatistic)) tupleToUsageStatistic

selectResourceById :: Connection -> Int -> IO [Resource]
selectResourceById conn id = selectById conn (selectByIdQuery (Proxy :: Proxy Resource)) id tupleToResource

selectAuthorById :: Connection -> Int -> IO [Author]
selectAuthorById conn id = selectById conn (selectByIdQuery (Proxy :: Proxy Author)) id tupleToAuthor

searchResources :: Connection -> Text -> IO [Resource]
searchResources conn term = search conn term "SELECT id, name, author_id, annotation, type_id, purpose, open_date, usage_period_days, conditions FROM resources WHERE MATCH(name, annotation, purpose) AGAINST (? IN NATURAL LANGUAGE MODE) OR name LIKE ?" [toField term, toField $ "%" <> term <> "%"] tupleToResource

searchAuthors :: Connection -> Text -> IO [Author]
searchAuthors conn term = search conn term "SELECT id, name, email, department_id FROM authors WHERE name LIKE ? OR email LIKE ?" [toField $ "%" <> term <> "%", toField $ "%" <> term <> "%"] tupleToAuthor

