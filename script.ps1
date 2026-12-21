$SUBSCRIPTION_ID = "13861d34-77db-4873-b5a2-66af5dcbc679"
$RG_NAME         = "rg-itt-dev"
$LOCATION        = "eastus"
$IDENTITY_NAME   = "id-github-itt-foundry-poc"
$GITHUB_REPO     = "AdnanShariqueXoriant/itt-foundry-iac-poc"

az account set --subscription $SUBSCRIPTION_ID

# 1. Create the User-Assigned Managed Identity
$identity = az identity create `
  --name $IDENTITY_NAME `
  --resource-group $RG_NAME `
  --location $LOCATION | ConvertFrom-Json

# 2. Add the GitHub OIDC Federated Credential
az identity federated-credential create `
  --name "github-dev-deploy" `
  --identity-name $IDENTITY_NAME `
  --resource-group $RG_NAME `
  --issuer "https://token.actions.githubusercontent.com" `
  --subject "repo:${GITHUB_REPO}:environment:development" `
  --audience "api://AzureADTokenExchange"

# 3. Assign Contributor role on the Resource Group
$rgId = az group show --name $RG_NAME --query id -o tsv
az role assignment create `
  --assignee-object-id $identity.principalId `
  --assignee-principal-type ServicePrincipal `
  --role "Contributor" `
  --scope $rgId

# 4. Print the 3 values you need for GitHub Secrets
Write-Host "AZURE_CLIENT_ID:       $($identity.clientId)"
Write-Host "AZURE_TENANT_ID:       $($identity.tenantId)"
Write-Host "AZURE_SUBSCRIPTION_ID: $SUBSCRIPTION_ID"

# AZURE_CLIENT_ID:       62b8a2c7-1445-4af2-ad4b-ae5f53474566
# AZURE_TENANT_ID:       7c10e4ef-1eb3-403a-9af7-c0aae38648ef
# AZURE_SUBSCRIPTION_ID: 13861d34-77db-4873-b5a2-66af5dcbc679

# Fetch User-Assigned Managed Identity details
$identity = az identity show `
  --name $IDENTITY_NAME `
  --resource-group $RG_NAME `
  --query "{clientId:clientId, tenantId:tenantId}" `
  -o json | ConvertFrom-Json

# Output values
Write-Host "AZURE_CLIENT_ID: $($identity.clientId)"
Write-Host "AZURE_TENANT_ID: $($identity.tenantId)"

############################

az account set --subscription $SUBSCRIPTION_ID

# 1. Get the Managed Identity
$identity = az identity show `
  --name $IDENTITY_NAME `
  --resource-group $RG_NAME | ConvertFrom-Json

# 2. Reset the Federated Credential with the EXACT subject from your GitHub log
az identity federated-credential delete `
  --name "github-dev-deploy" `
  --identity-name $IDENTITY_NAME `
  --resource-group $RG_NAME `
  --yes 2>$null

az identity federated-credential create `
  --name "github-dev-deploy" `
  --identity-name $IDENTITY_NAME `
  --resource-group $RG_NAME `
  --issuer "https://token.actions.githubusercontent.com" `
  --subject "repo:AdnanShariqueXoriant@369411022/itt-foundry-iac-poc@1497734474:environment:development" `
  --audience "api://AzureADTokenExchange"

# 3. Ensure Contributor role is assigned on the Resource Group
$rgId = az group show --name $RG_NAME --query id -o tsv
az role assignment create `
  --assignee-object-id $identity.principalId `
  --assignee-principal-type ServicePrincipal `
  --role "Contributor" `
  --scope $rgId

# 4. Print the exact 3 values to paste into GitHub
Write-Host "`n--- COPY THESE 3 VALUES INTO GITHUB ENVIRONMENT SECRETS ---" -ForegroundColor Green
Write-Host "AZURE_CLIENT_ID       = $($identity.clientId)"
Write-Host "AZURE_TENANT_ID       = $($identity.tenantId)"
Write-Host "AZURE_SUBSCRIPTION_ID = $SUBSCRIPTION_ID"

#################################

az account set --subscription $SUBSCRIPTION_ID
$principalId = az identity show --name $IDENTITY_NAME --resource-group $RG_NAME --query principalId -o tsv
$rgId        = az group show --name $RG_NAME --query id -o tsv

az role assignment create `
  --assignee-object-id $principalId `
  --assignee-principal-type ServicePrincipal `
  --role "Foundry User" `
  --scope $rgId

--------------------------------------

$SubscriptionId = "13861d34-77db-4873-b5a2-66af5dcbc679"
$ResourceGroup  = "rg-itt-test"
$IdentityName   = "id-github-itt-foundry-test"

az account set --subscription $SubscriptionId

# Auto-detect the location of rg-itt-test
$Location = az group show --name $ResourceGroup --query location -o tsv
$rgId     = az group show --name $ResourceGroup --query id -o tsv

# 1. Create the dedicated User-Assigned Managed Identity for test
$identity = az identity create `
  --name $IdentityName `
  --resource-group $ResourceGroup `
  --location $Location | ConvertFrom-Json

# 2. Add the GitHub OIDC Federated Credential scoped ONLY to the 'test' environment
az identity federated-credential create `
  --name "github-test-deploy" `
  --identity-name $IdentityName `
  --resource-group $ResourceGroup `
  --issuer "https://token.actions.githubusercontent.com" `
  --subject "repo:AdnanShariqueXoriant@369411022/itt-foundry-iac-poc@1497734474:environment:test" `
  --audience "api://AzureADTokenExchange"

# 3. Assign Contributor and Azure AI User roles strictly on rg-itt-test
az role assignment create `
  --assignee-object-id $identity.principalId `
  --assignee-principal-type ServicePrincipal `
  --role "Contributor" `
  --scope $rgId

az role assignment create `
  --assignee-object-id $identity.principalId `
  --assignee-principal-type ServicePrincipal `
  --role "Foundry User" `
  --scope $rgId

# 4. Print the 3 values to paste into the GitHub 'test' Environment
Write-Host "`n--- COPY THESE 3 VALUES INTO GITHUB 'test' ENVIRONMENT SECRETS ---" -ForegroundColor Green
Write-Host "AZURE_CLIENT_ID       = $($identity.clientId)"
Write-Host "AZURE_TENANT_ID       = $($identity.tenantId)"
Write-Host "AZURE_SUBSCRIPTION_ID = $SubscriptionId"

# AZURE_CLIENT_ID       = 121c54eb-53b8-4aef-b1ed-bd9b2525ec17
# AZURE_TENANT_ID       = 7c10e4ef-1eb3-403a-9af7-c0aae38648ef
# AZURE_SUBSCRIPTION_ID = 13861d34-77db-4873-b5a2-66af5dcbc679
