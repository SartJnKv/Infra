# Script to push to GitHub
# First, create the repository on GitHub at https://github.com/new
# Name it: Infra
# Then run this script

Write-Host "Checking repository status..." -ForegroundColor Cyan
cd "C:\Users\Sarthak Jain\Desktop\Study Material\Projects\Infra"

Write-Host "`nCurrent branch and commits:" -ForegroundColor Yellow
git log --oneline -3

Write-Host "`nAttempting to push to GitHub..." -ForegroundColor Cyan
git push -u origin master

if ($LASTEXITCODE -eq 0) {
    Write-Host "`nSuccessfully pushed to GitHub!" -ForegroundColor Green
} else {
    Write-Host "`nPush failed. Common issues:" -ForegroundColor Red
    Write-Host "1. Repository doesn't exist - Create it at https://github.com/new (name: Infra)" -ForegroundColor Yellow
    Write-Host "2. Authentication issue - Update your PAT with 'workflow' scope" -ForegroundColor Yellow
    Write-Host "3. Repository name mismatch - Check your remote URL" -ForegroundColor Yellow
}

