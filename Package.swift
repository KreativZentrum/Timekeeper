// swift-tools-version: 5.9
import PackageDescription
let package = Package(name:"Timekeeper",platforms:[.macOS(.v14)],targets:[
    .executableTarget(name:"Timekeeper",path:".",exclude:["Tests","Widget","project.yml","README.md","USER-MANUAL.md","Guide"],sources:["App/Timekeeper.swift","App/SharedFile.swift","Shared/Ledger.swift"],resources:[.copy("App/Timekeeper.html")])
])
