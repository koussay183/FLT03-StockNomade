# Met à jour le sommaire du cahier des charges puis l'exporte en PDF avec Microsoft Word.
# Usage : powershell -File tools/docx_to_pdf.ps1
$root = Split-Path -Parent $PSScriptRoot
$docx = Join-Path $root "cahier-des-charges\Cahier_des_charges_FLT03_StockNomade.docx"
$pdf  = [IO.Path]::ChangeExtension($docx, ".pdf")

$word = New-Object -ComObject Word.Application
$word.Visible = $false
try {
    $doc = $word.Documents.Open($docx)
    $doc.Fields.Update() | Out-Null
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
    $doc.Save()
    $doc.SaveAs2($pdf, 17)   # 17 = wdFormatPDF
    $doc.Close()
    Write-Output "PDF : $pdf"
} finally {
    $word.Quit()
}
