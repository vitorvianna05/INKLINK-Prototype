$ErrorActionPreference='Stop'
. 'C:/Users/INFIS001125/Documents/ChatGPT/InkLink-Platform/src/backend/scripts/integration/Integration.Common.ps1'
$secrets=Get-IntegrationSecrets
$file=Join-Path $IntegrationRoot 'mock-accounts.json'
$accounts=if(Test-Path $file){@(Get-Content $file -Raw|ConvertFrom-Json -AsHashtable)}else{@()}
$names=@('Rafael Moura','Beatriz Lima','Lucas Ribeiro','Camila Torres','Diego Santos','Julia Vieira','Pedro Almeida','Marina Costa','Bruno Ferreira','Ana Oliveira')
for($i=0;$i -lt 10;$i++){
 $role=if($i -lt 5){'artist'}else{'client'}
 $number=($i%5)+1
 $email="$role$number@mock.inklink.test"
 $account=$accounts|Where-Object Email -eq $email|Select-Object -First 1
 $admin=Invoke-RestMethod 'https://localhost:5289/realms/master/protocol/openid-connect/token' -Method Post -ContentType 'application/x-www-form-urlencoded' -Body @{grant_type='password';client_id='admin-cli';username='admin';password=$secrets.KEYCLOAK_ADMIN_PASSWORD} -TimeoutSec 30
 $headers=@{Authorization='Bearer '+$admin.access_token}
 $users=Invoke-RestMethod "https://localhost:5289/admin/realms/inklink/users?exact=true&username=$email" -Headers $headers -TimeoutSec 20
 if($users.Count -gt 1){throw "Ambiguous user: $email"}
 if(!$account){
  if($users.Count){throw "Existing unmanaged user: $email"}
  $account=@{Email=$email;Password=('InkLink!'+[Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(8)));Role=$role;Name=$names[$i]}
  $accounts+=,$account
  $accounts|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $file -Encoding utf8
 }
 if(!$users.Count){
  $parts=$account.Name.Split(' ',2)
  $body=@{username=$email;email=$email;enabled=$true;emailVerified=$true;firstName=$parts[0];lastName=$parts[1];requiredActions=@();credentials=@(@{type='password';value=$account.Password;temporary=$false})}|ConvertTo-Json -Depth 10
  $null=Invoke-WebRequest 'https://localhost:5289/admin/realms/inklink/users' -Method Post -Headers $headers -ContentType 'application/json' -Body $body -TimeoutSec 20
  $users=Invoke-RestMethod "https://localhost:5289/admin/realms/inklink/users?exact=true&username=$email" -Headers $headers -TimeoutSec 20
 }
 if($account.Subject -and $account.Subject -ne $users[0].id){throw 'Identity mismatch'}
 $account.Subject=$users[0].id
 $token=Invoke-RestMethod 'https://localhost:5289/realms/inklink/protocol/openid-connect/token' -Method Post -ContentType 'application/x-www-form-urlencoded' -Body @{grant_type='password';client_id='inklink-integration-users';username=$email;password=$account.Password} -TimeoutSec 30
 $userHeaders=@{Authorization='Bearer '+$token.access_token}
 $profile=Invoke-RestMethod 'https://localhost:5291/api/v1/profiles/me' -Headers $userHeaders -TimeoutSec 20
 if($role -eq 'artist'){
  $owner=@{IdentityDatabase__ConnectionString=('Host=127.0.0.1;Port=55329;Database=inklink_identity;Username=inklink_identity_owner;Password='+$secrets.IDENTITY_OWNER_PASSWORD)}
  $dll=Join-Path $IntegrationRepo 'src/backend/services/Identity/tools/InkLink.Identity.Admin/bin/Release/net10.0/InkLink.Identity.Admin.dll'
  $null=Start-IntegrationDotnet -Arguments @($dll,'grant-artist','https://localhost:5289/realms/inklink',$account.Subject) -Environment $owner -Log "$IntegrationRoot/mock-artist-$number.log" -Wait
  $styles=@('Blackwork','Fineline','Realismo','Old School','Aquarela')
  $body=@{name=$account.Name;studio="Estudio Mock $number";city='São Paulo';biography='Perfil fictício para demonstração e testes locais do InkLink.';styles=@($styles[$i]);startingPrice=(250+100*$number)}|ConvertTo-Json
  $artist=Invoke-RestMethod 'https://localhost:5291/api/v1/artists/me' -Method Put -Headers $userHeaders -ContentType 'application/json' -Body $body -TimeoutSec 20
  $account.ArtistId=$artist.id
  $null=Invoke-RestMethod 'https://localhost:5291/api/v1/scheduling/artist-context' -Headers $userHeaders -TimeoutSec 20
 }
 $profile=Invoke-RestMethod 'https://localhost:5291/api/v1/profiles/me' -Headers $userHeaders -TimeoutSec 20
 if('Client' -notin $profile.roles -or ($role -eq 'artist' -and 'Artist' -notin $profile.roles) -or ($role -eq 'client' -and 'Artist' -in $profile.roles)){throw "Role verification failed: $email"}
 $account.ProfileId=$profile.id
 $account.VerifiedAt=[DateTimeOffset]::UtcNow.ToString('o')
 $accounts|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $file -Encoding utf8
 Write-Host "Verified: $email ($role)"
}
Write-Host "Ten accounts verified. Credentials: $file"
