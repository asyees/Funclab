{-# LANGUAGE OverloadedStrings #-}
module Main where

import Database.MySQL.Simple
import Database.Model
import Database.Schema
import Database.Operations
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Data.Time (Day, getCurrentTime)
import Data.Time.Format (parseTimeM, defaultTimeLocale, formatTime)
import System.IO (hFlush, stdout)
import Control.Exception (try, SomeException)

main :: IO ()
main = do
    putStrLn "=== Department Information Resources System ==="
    putStrLn ""
    
    -- Initialize database connection
    result <- try getConnection :: IO (Either SomeException Connection)
    case result of
        Left err -> do
            putStrLn $ "Error connecting to database: " ++ show err
            putStrLn "Please make sure MySQL is running (docker-compose up -d)"
            return ()
        Right conn -> do
            putStrLn "Connected to database successfully!"
            putStrLn ""
            interactiveMenu conn
            close conn

interactiveMenu :: Connection -> IO ()
interactiveMenu conn = do
    putStrLn "Select an operation:"
    putStrLn "1. Create Resource"
    putStrLn "2. List All Resources"
    putStrLn "3. Search Resources"
    putStrLn "4. Update Resource"
    putStrLn "5. Create Author"
    putStrLn "6. List All Authors"
    putStrLn "7. Search Authors"
    putStrLn "8. Create User"
    putStrLn "9. List All Users"
    putStrLn "10. Create Usage Statistic"
    putStrLn "11. List Usage Statistics"
    putStrLn "0. Exit"
    putStr "Your choice: "
    hFlush stdout
    choice <- getLine
    putStrLn ""
    
    case choice of
        "1" -> createResourceMenu conn >> interactiveMenu conn
        "2" -> listResources conn >> interactiveMenu conn
        "3" -> searchResourcesMenu conn >> interactiveMenu conn
        "4" -> updateResourceMenu conn >> interactiveMenu conn
        "5" -> createAuthorMenu conn >> interactiveMenu conn
        "6" -> listAuthors conn >> interactiveMenu conn
        "7" -> searchAuthorsMenu conn >> interactiveMenu conn
        "8" -> createUserMenu conn >> interactiveMenu conn
        "9" -> listUsers conn >> interactiveMenu conn
        "10" -> createUsageStatisticMenu conn >> interactiveMenu conn
        "11" -> listUsageStatistics conn >> interactiveMenu conn
        "0" -> putStrLn "Goodbye!"
        _ -> do
            putStrLn "Invalid choice. Please try again."
            putStrLn ""
            interactiveMenu conn

-- Resource operations
createResourceMenu :: Connection -> IO ()
createResourceMenu conn = do
    putStrLn "--- Create New Resource ---"
    putStr "Resource name: "
    hFlush stdout
    name <- TIO.getLine
    putStr "Author ID (optional, press Enter to skip): "
    hFlush stdout
    authIdStr <- getLine
    putStr "Annotation: "
    hFlush stdout
    annot <- TIO.getLine
    putStr "Type ID (optional): "
    hFlush stdout
    typeIdStr <- getLine
    putStr "Purpose: "
    hFlush stdout
    purpose <- TIO.getLine
    putStr "Usage period in days (optional): "
    hFlush stdout
    periodStr <- getLine
    putStr "Conditions: "
    hFlush stdout
    conditions <- TIO.getLine
    
    let authId = if null authIdStr then Nothing else Just (read authIdStr)
        typeId = if null typeIdStr then Nothing else Just (read typeIdStr)
        period = if null periodStr then Nothing else Just (read periodStr)
        resource = Resource Nothing name authId (if T.null annot then Nothing else Just annot) typeId
                         (if T.null purpose then Nothing else Just purpose) Nothing period
                         (if T.null conditions then Nothing else Just conditions)
    
    result <- try (insert conn resource) :: IO (Either SomeException Int64)
    case result of
        Left err -> putStrLn $ "Error: " ++ show err
        Right _ -> putStrLn "Resource created successfully!"
    putStrLn ""

listResources :: Connection -> IO ()
listResources conn = do
    putStrLn "--- All Resources ---"
    resources <- selectAllResources conn
    mapM_ printResource resources
    putStrLn ""

printResource :: Resource -> IO ()
printResource res = do
    putStrLn $ "ID: " ++ show (resourceId res)
    TIO.putStrLn $ "Name: " <> resourceName res
    putStrLn $ "Author ID: " ++ show (resourceAuthorId res)
    maybe (return ()) (\a -> TIO.putStrLn $ "Annotation: " <> a) (resourceAnnotation res)
    putStrLn ""

searchResourcesMenu :: Connection -> IO ()
searchResourcesMenu conn = do
    putStr "Enter search term: "
    hFlush stdout
    term <- TIO.getLine
    putStrLn $ "--- Search Results for: " ++ T.unpack term ++ " ---"
    results <- searchResources conn term
    mapM_ printResource results
    putStrLn ""

updateResourceMenu :: Connection -> IO ()
updateResourceMenu conn = do
    putStr "Enter resource ID to update: "
    hFlush stdout
    idStr <- getLine
    let id = read idStr
    results <- selectResourceById conn id
    case results of
        [] -> putStrLn "Resource not found."
        [existing] -> do
            putStr "New name (press Enter to keep current): "
            hFlush stdout
            newName <- TIO.getLine
            let updated = existing { resourceName = if T.null newName then resourceName existing else newName }
            result <- try (update conn updated) :: IO (Either SomeException Int64)
            case result of
                Left err -> putStrLn $ "Error: " ++ show err
                Right _ -> putStrLn "Resource updated successfully!"
        _ -> putStrLn "Multiple resources found (unexpected)."
    putStrLn ""

-- Author operations
createAuthorMenu :: Connection -> IO ()
createAuthorMenu conn = do
    putStrLn "--- Create New Author ---"
    putStr "Author name: "
    hFlush stdout
    name <- TIO.getLine
    putStr "Email (optional): "
    hFlush stdout
    email <- TIO.getLine
    putStr "Department ID (optional): "
    hFlush stdout
    deptIdStr <- getLine
    
    let email' = if T.null email then Nothing else Just email
        deptId = if null deptIdStr then Nothing else Just (read deptIdStr)
        author = Author Nothing name email' deptId
    
    result <- try (insert conn author) :: IO (Either SomeException Int64)
    case result of
        Left err -> putStrLn $ "Error: " ++ show err
        Right _ -> putStrLn "Author created successfully!"
    putStrLn ""

listAuthors :: Connection -> IO ()
listAuthors conn = do
    putStrLn "--- All Authors ---"
    authors <- selectAllAuthors conn
    mapM_ printAuthor authors
    putStrLn ""

printAuthor :: Author -> IO ()
printAuthor auth = do
    putStrLn $ "ID: " ++ show (authorId auth)
    TIO.putStrLn $ "Name: " <> authorName auth
    maybe (return ()) (\e -> TIO.putStrLn $ "Email: " <> e) (authorEmail auth)
    putStrLn $ "Department ID: " ++ show (authorDeptId auth)
    putStrLn ""

searchAuthorsMenu :: Connection -> IO ()
searchAuthorsMenu conn = do
    putStr "Enter search term: "
    hFlush stdout
    term <- TIO.getLine
    putStrLn $ "--- Search Results for: " ++ T.unpack term ++ " ---"
    results <- searchAuthors conn term
    mapM_ printAuthor results
    putStrLn ""

-- User operations
createUserMenu :: Connection -> IO ()
createUserMenu conn = do
    putStrLn "--- Create New User ---"
    putStr "User name: "
    hFlush stdout
    name <- TIO.getLine
    putStr "Email: "
    hFlush stdout
    email <- TIO.getLine
    putStr "Role (default: user): "
    hFlush stdout
    role <- TIO.getLine
    putStr "Department ID (optional): "
    hFlush stdout
    deptIdStr <- getLine
    
    let role' = if T.null role then "user" else role
        deptId = if null deptIdStr then Nothing else Just (read deptIdStr)
        user = User Nothing name email role' deptId
    
    result <- try (insert conn user) :: IO (Either SomeException Int64)
    case result of
        Left err -> putStrLn $ "Error: " ++ show err
        Right _ -> putStrLn "User created successfully!"
    putStrLn ""

listUsers :: Connection -> IO ()
listUsers conn = do
    putStrLn "--- All Users ---"
    users <- selectAllUsers conn
    mapM_ printUser users
    putStrLn ""

printUser :: User -> IO ()
printUser u = do
    putStrLn $ "ID: " ++ show (userId u)
    TIO.putStrLn $ "Name: " <> userName u
    TIO.putStrLn $ "Email: " <> userEmail u
    TIO.putStrLn $ "Role: " <> userRole u
    putStrLn $ "Department ID: " ++ show (userDeptId u)
    putStrLn ""

-- Usage Statistics operations
createUsageStatisticMenu :: Connection -> IO ()
createUsageStatisticMenu conn = do
    putStrLn "--- Create Usage Statistic ---"
    putStr "Resource ID: "
    hFlush stdout
    resIdStr <- getLine
    putStr "User ID (optional): "
    hFlush stdout
    userIdStr <- getLine
    putStr "Duration in minutes: "
    hFlush stdout
    durStr <- getLine
    putStr "Action type (default: view): "
    hFlush stdout
    actType <- TIO.getLine
    
    now <- getCurrentTime
    let resId = read resIdStr
        userId = if null userIdStr then Nothing else Just (read userIdStr)
        dur = if null durStr then 0 else read durStr
        actType' = if T.null actType then "view" else actType
        stat = UsageStatistic Nothing resId userId now dur actType' Nothing
    
    result <- try (insert conn stat) :: IO (Either SomeException Int64)
    case result of
        Left err -> putStrLn $ "Error: " ++ show err
        Right _ -> putStrLn "Usage statistic created successfully!"
    putStrLn ""

listUsageStatistics :: Connection -> IO ()
listUsageStatistics conn = do
    putStrLn "--- All Usage Statistics ---"
    stats <- selectAllUsageStatistics conn
    mapM_ printUsageStatistic stats
    putStrLn ""

printUsageStatistic :: UsageStatistic -> IO ()
printUsageStatistic stat = do
    putStrLn $ "ID: " ++ show (statId stat)
    putStrLn $ "Resource ID: " ++ show (statResourceId stat)
    putStrLn $ "User ID: " ++ show (statUserId stat)
    putStrLn $ "Access Date: " ++ show (statAccessDate stat)
    putStrLn $ "Duration: " ++ show (statDurationMinutes stat) ++ " minutes"
    TIO.putStrLn $ "Action Type: " <> statActionType stat
    maybe (return ()) (\ip -> TIO.putStrLn $ "IP: " <> ip) (statIpAddress stat)
    putStrLn ""

