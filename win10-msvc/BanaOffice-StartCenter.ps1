# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.

# BanaOffice Start Center prototype for Windows.
# Requires Windows PowerShell 5.1 and a BanaOffice installation.
[CmdletBinding()]
param(
    [string] $OfficeRoot = (Split-Path -Parent $MyInvocation.MyCommand.Path)
)

$ErrorActionPreference = 'Stop'
$Program = Join-Path $OfficeRoot 'program'
$Soffice = Join-Path $Program 'soffice.exe'
if (!(Test-Path -LiteralPath $Soffice)) {
    $candidate = Join-Path $OfficeRoot 'OpenOffice\program\soffice.exe'
    if (Test-Path -LiteralPath $candidate) { $Soffice = $candidate }
}
if (!(Test-Path -LiteralPath $Soffice)) {
    [System.Windows.MessageBox]::Show("Could not find program\soffice.exe. Set -OfficeRoot to the installed BanaOffice folder.","BanaOffice","OK","Error") | Out-Null
    exit 1
}

Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="BanaOffice" Height="620" Width="920" MinHeight="540" MinWidth="760"
        WindowStartupLocation="CenterScreen" Background="#0B1220" Foreground="#E7EEF9">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#15243A"/><Setter Property="Foreground" Value="#E7EEF9"/>
      <Setter Property="BorderBrush" Value="#2A3C57"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="16,11"/><Setter Property="FontSize" Value="14"/>
      <Setter Property="Cursor" Value="Hand"/><Setter Property="Margin" Value="5"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12" Padding="{TemplateBinding Padding}">
          <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#1F3554"/><Setter Property="BorderBrush" Value="#5BA8FF"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter Property="Opacity" Value="0.8"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Grid Margin="26">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <Grid Grid.Row="0">
      <StackPanel><TextBlock Text="BanaOffice" FontSize="30" FontWeight="SemiBold"/><TextBlock Text="Your workspace. Your ideas." Foreground="#8FA6C4" Margin="0,4,0,0"/></StackPanel>
      <Button x:Name="ThemeButton" Content="☼  Theme" HorizontalAlignment="Right" VerticalAlignment="Top" Padding="12,8"/>
    </Grid>
    <Border Grid.Row="1" Background="#101D30" BorderBrush="#243751" BorderThickness="1" CornerRadius="16" Padding="16" Margin="0,22,0,18">
      <StackPanel><TextBlock Text="Create something new" FontSize="17" FontWeight="SemiBold" Margin="2,0,0,10"/>
        <UniformGrid Columns="3">
          <Button x:Name="Writer" Height="72"><StackPanel><TextBlock Text="▤  Writer" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Document" FontSize="11" Foreground="#8FA6C4" Margin="0,5,0,0"/></StackPanel></Button>
          <Button x:Name="Sheets" Height="72"><StackPanel><TextBlock Text="▦  Sheets" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Spreadsheet" FontSize="11" Foreground="#8FA6C4" Margin="0,5,0,0"/></StackPanel></Button>
          <Button x:Name="Slides" Height="72"><StackPanel><TextBlock Text="▧  Slides" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Presentation" FontSize="11" Foreground="#8FA6C4" Margin="0,5,0,0"/></StackPanel></Button>
        </UniformGrid>
      </StackPanel>
    </Border>
    <Grid Grid.Row="2">
      <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="300"/></Grid.ColumnDefinitions>
      <Border Background="#101D30" BorderBrush="#243751" BorderThickness="1" CornerRadius="16" Padding="16" Margin="0,0,12,0">
        <StackPanel><TextBlock Text="Recent files" FontSize="17" FontWeight="SemiBold"/><TextBlock Text="Open a document from your device." Foreground="#8FA6C4" Margin="0,6,0,14"/>
          <Button x:Name="OpenFile" Content="＋  Open file…" HorizontalAlignment="Left"/>
          <Button x:Name="OpenFolder" Content="Browse folders" HorizontalAlignment="Left"/>
          <TextBlock x:Name="RecentInfo" Text="Recent-file history is not enabled in this prototype." TextWrapping="Wrap" Foreground="#8FA6C4" Margin="8,12,8,0"/>
        </StackPanel>
      </Border>
      <Border Grid.Column="1" Background="#101D30" BorderBrush="#243751" BorderThickness="1" CornerRadius="16" Padding="16">
        <StackPanel><TextBlock Text="Quick actions" FontSize="17" FontWeight="SemiBold"/>
          <Button x:Name="Pdf" Content="Export / open PDF workflow" HorizontalAlignment="Stretch" Margin="0,14,0,5"/>
          <Button x:Name="Help" Content="Help & project website" HorizontalAlignment="Stretch"/>
          <TextBlock Text="Offline-first • No account required" Foreground="#8FA6C4" TextWrapping="Wrap" Margin="4,18,4,0"/>
        </StackPanel>
      </Border>
    </Grid>
    <TextBlock Grid.Row="3" Text="Independent project based on Apache OpenOffice • Apache License 2.0" Foreground="#7187A4" FontSize="11" Margin="0,16,0,0"/>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
function Find-Control([string]$name) { $window.FindName($name) }
function Launch-App([string]$mode, [string]$file = '') {
    $argsList = @($mode, '--nologo')
    if ($file) { $argsList = @('--nologo', $file) }
    Start-Process -FilePath $Soffice -ArgumentList $argsList | Out-Null
}
(Find-Control 'Writer').Add_Click({ Launch-App '--writer' })
(Find-Control 'Sheets').Add_Click({ Launch-App '--calc' })
(Find-Control 'Slides').Add_Click({ Launch-App '--impress' })
(Find-Control 'OpenFile').Add_Click({
    $dialog = New-Object Microsoft.Win32.OpenFileDialog
    $dialog.Filter = 'Office documents|*.odt;*.ods;*.odp;*.doc;*.docx;*.xls;*.xlsx;*.ppt;*.pptx;*.pdf|All files|*.*'
    if ($dialog.ShowDialog()) { Launch-App '' $dialog.FileName }
})
(Find-Control 'OpenFolder').Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    Add-Type -AssemblyName System.Windows.Forms
    if ($dialog.ShowDialog() -eq 'OK') { Start-Process explorer.exe $dialog.SelectedPath }
})
(Find-Control 'Pdf').Add_Click({
    $dialog = New-Object Microsoft.Win32.OpenFileDialog
    $dialog.Filter = 'PDF files|*.pdf'
    if ($dialog.ShowDialog()) { Start-Process $dialog.FileName }
})
(Find-Control 'Help').Add_Click({ Start-Process 'https://bruce-bana.github.io/BanaOffice/' })
(Find-Control 'ThemeButton').Add_Click({
    if ($window.Background.ToString() -eq '#0B1220') {
        $window.Background = '#F2F6FC'; $window.Foreground = '#142238'
        (Find-Control 'ThemeButton').Content = '☾  Dark'
    } else {
        $window.Background = '#0B1220'; $window.Foreground = '#E7EEF9'
        (Find-Control 'ThemeButton').Content = '☼  Light'
    }
})
$window.ShowDialog() | Out-Null
