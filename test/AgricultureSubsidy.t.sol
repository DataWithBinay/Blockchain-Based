// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/AgricultureSubsidy.sol";


contract AgricultureSubsidyTest is Test {


    AgricultureSubsidy agriculture;


    address government = address(1);

    address farmer = address(2);



    function setUp() public {

        vm.prank(government);

        agriculture = new AgricultureSubsidy();

    }



    function testRegisterFarmer() public {


        vm.prank(government);


        agriculture.registerFarmer(

            "Ram Sharma",

            "123456",

            "Kathmandu",

            farmer

        );


        AgricultureSubsidy.Farmer memory farmerRecord = agriculture.getFarmer(1);
        assertEq(farmerRecord.name, "Ram Sharma");

    }

function testApproveFarmer() public {

    vm.startPrank(government);


    agriculture.registerFarmer(
        "Ram Sharma",
        "123456",
        "Kathmandu",
        farmer
    );


    agriculture.approveFarmer(1);


    AgricultureSubsidy.Farmer memory farmerRecord = agriculture.getFarmer(1);


    assertTrue(farmerRecord.approved);


    vm.stopPrank();
}
function testAddEquipment() public {

    address supplier = address(3);

    vm.startPrank(government);

    agriculture.addSupplier(supplier);
    agriculture.addEquipment(
        "Power Tiller",
        50,
        supplier
    );

    vm.stopPrank();

    AgricultureSubsidy.Equipment memory equipment = agriculture.getEquipment(1);

    assertEq(equipment.name, "Power Tiller");
    assertEq(equipment.stock, 50);
    assertEq(equipment.supplier, supplier);

}
function testCreateSubsidy() public {

    vm.prank(government);

    agriculture.createSubsidy(
        "Tractor Subsidy",
        100000,
        150000
    );

    AgricultureSubsidy.Subsidy memory subsidy = agriculture.getSubsidy(1);
    assertEq(subsidy.title, "Tractor Subsidy");
    assertEq(subsidy.amount, 100000);
    assertEq(subsidy.budget, 150000);
    assertTrue(subsidy.active);
}
function testApplyForSubsidy() public {

    // Government registers farmer
    vm.startPrank(government);

    agriculture.registerFarmer(
        "Ram Sharma",
        "123456",
        "Kathmandu",
        farmer
    );

    agriculture.approveFarmer(1);

    agriculture.createSubsidy(
        "Tractor Subsidy",
        100000,
        150000
    );

    vm.stopPrank();

    // Farmer applies
    vm.prank(farmer);

    agriculture.applyForSubsidy(1);

    (
        ,
        uint256 farmerId,
        uint256 subsidyId,
        ,
        AgricultureSubsidy.Status status,
        bool claimed
    ) = agriculture.applications(1);

    assertEq(farmerId, 1);
    assertEq(subsidyId, 1);
    assertEq(uint(status),
            uint(AgricultureSubsidy.Status.Pending));
    assertFalse(claimed);
}

function testApproveApplication() public {

    // Government setup
    vm.startPrank(government);

    agriculture.registerFarmer(
        "Ram Sharma",
        "123456",
        "Kathmandu",
        farmer
    );

    agriculture.approveFarmer(1);

    agriculture.createSubsidy(
        "Tractor Subsidy",
        100000,
        150000
    );

    vm.stopPrank();

    // Farmer applies
    vm.prank(farmer);
    agriculture.applyForSubsidy(1);

    // Government approves application
    vm.prank(government);
    agriculture.approveApplication(1);

    assertTrue(
        agriculture.isApplicationApproved(1)
    );
}

function testDistributeEquipment() public {

    // Government setup
    vm.startPrank(government);

    agriculture.registerFarmer(
        "Ram Sharma",
        "123456",
        "Kathmandu",
        farmer
    );

    agriculture.approveFarmer(1);

    agriculture.createSubsidy(
        "Tractor Subsidy",
        100000,
        150000
    );

    address supplier = address(3);
    agriculture.addSupplier(supplier);
    agriculture.addEquipment(
        "Tractor",
        20,
        supplier
    );

    vm.stopPrank();

    // Farmer applies
    vm.prank(farmer);
    agriculture.applyForSubsidy(1);

    // Government approves application
    vm.startPrank(government);

    agriculture.approveApplication(1);

    agriculture.distributeEquipment(
        1,
        1,
        1
    );

    vm.stopPrank();

    // Verify equipment stock
    AgricultureSubsidy.Equipment memory equipment = agriculture.getEquipment(1);
    assertEq(equipment.stock, 19);

    // Verify application claimed
    AgricultureSubsidy.Application memory application = agriculture.getApplication(1);
    assertTrue(application.claimed);
}

}