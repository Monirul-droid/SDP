const hre = require("hardhat");

async function main() {
    const c = await (await hre.ethers.getContractFactory("DocumentRegistry")).deploy();
    console.log("deploy  ", (await c.deploymentTransaction().wait()).gasUsed.toString());

    const register = [], revoke = [];
    for (let i = 0; i < 10; i++) {
        const id = hre.ethers.sha256(hre.ethers.toUtf8Bytes("id" + i));
        const h = hre.ethers.sha256(hre.ethers.toUtf8Bytes("file" + i));
        register.push(Number((await (await c.registerDocument(id, h)).wait()).gasUsed));
        revoke.push(Number((await (await c.revokeDocument(id)).wait()).gasUsed));
    }
    console.log("register", Math.min(...register), "to", Math.max(...register));
    console.log("revoke  ", Math.min(...revoke), "to", Math.max(...revoke));
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});