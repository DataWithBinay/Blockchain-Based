// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract AgricultureSubsidy {

    /*//////////////////////////////////////////////////////////////
                            OWNER
    //////////////////////////////////////////////////////////////*/

    address public owner;
    address public pendingOwner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    modifier onlyGovernment() {
        require(isGovernment(msg.sender), "Only government can perform this action");
        _;
    }

    modifier onlySupplier() {
        require(suppliers[msg.sender], "Only supplier can perform this action");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        government[msg.sender] = true;
        paused = false;
    }

    function isGovernment(address _account) public view returns (bool) {
        return government[_account];
    }

    /*//////////////////////////////////////////////////////////////
                            COUNTERS
    //////////////////////////////////////////////////////////////*/

    uint256 public farmerCount;
    uint256 public equipmentCount;
    uint256 public subsidyCount;
    uint256 public applicationCount;
    uint256 public distributionCount;

    /*//////////////////////////////////////////////////////////////
                            STRUCTS
    //////////////////////////////////////////////////////////////*/
     enum Status{
        Pending,
        Approved,
        Rejected
        }

    struct Farmer {
        uint256 id;
        string name;
        bytes32 citizenshipHash;
        string district;
        bool approved;
        bool selfVerified;
        uint256 approvedAt;
        uint256 verifiedAt;
        address wallet;
        bool exists;
    }

    struct Equipment {
        uint256 id;
        string name;
        uint256 stock;
        address supplier;
        bool exists;
    }

    struct Subsidy {
        uint256 id;
        string title;
        uint256 amount;
        uint256 budget;
        uint256 spent;
        bool active;
    }

    mapping(address => bool) public government;
    mapping(address => bool) public suppliers;
    mapping(address => uint256[]) public supplierEquipments;
    bool public paused;

    struct Application {

    uint256 id;

    uint256 farmerId;

    uint256 subsidyId;

    uint256 appliedAt;

    Status status;

    bool claimed;
}

    struct Distribution {
        uint256 id;
        uint256 farmerId;
        uint256 equipmentId;
        uint256 quantity;
        uint256 timestamp;
    }

    /*//////////////////////////////////////////////////////////////
                            STORAGE
    //////////////////////////////////////////////////////////////*/

    mapping(uint256 => Farmer) public farmers;

    mapping(address => bool) public farmerRegistered;

    mapping(uint256 => Equipment) public equipments;

    mapping(uint256 => Subsidy) public subsidies;

    mapping(uint256 => Application) public applications;

    mapping(uint256 => Distribution) public distributions;

    mapping(address => uint256) public farmerIdByWallet;

    mapping(uint256 => mapping(uint256 => bool)) public hasApplied;

    mapping(uint256 => uint256[]) public farmerApplications;

    mapping(uint256 => uint256[]) public farmerDistributions;
    mapping(uint256 => string[]) private farmerHistory;

    /*//////////////////////////////////////////////////////////////
                            EVENTS
    //////////////////////////////////////////////////////////////*/

    event FarmerRegistered(
        uint256 indexed farmerId,
        address wallet
    );

    event GovernmentAdded(
        address indexed account
    );

    event GovernmentRemoved(
        address indexed account
    );

    event SupplierAdded(
        address indexed supplier
    );

    event SupplierRemoved(
        address indexed supplier
    );

    event FarmerSelfVerified(
        uint256 indexed farmerId,
        address indexed wallet
    );

    event Paused(
        address account
    );

    event Unpaused(
        address account
    );

    event SubsidyBudgetUpdated(
        uint256 indexed subsidyId,
        uint256 newBudget
    );

    event EquipmentAdded(
        uint256 indexed equipmentId,
        string name,
        address indexed supplier
    );

    event FarmerApproved(
        uint256 indexed farmerId
    );

    event FarmerHistoryAdded(
        uint256 indexed farmerId,
        string note
    );

    event SubsidyCreated(
        uint256 indexed subsidyId,
        string title
    );

    event SubsidyApplied(
        uint256 indexed applicationId,
        uint256 farmerId
    );

    event SubsidyApproved(
        uint256 indexed applicationId
    );

    event EquipmentDistributed(
        uint256 indexed distributionId,
        uint256 farmerId,
        uint256 equipmentId
    );

    event EquipmentStockUpdated(
    uint256 indexed equipmentId,
    uint256 newStock
);

event ApplicationRejected(
    uint256 indexed applicationId
);

event OwnershipTransferred(
    address indexed previousOwner,
    address indexed newOwner
);
    
    function registerFarmer(
    string memory _name,
    string memory _citizenshipNumber,
    string memory _district,
    address _wallet
)
    public
    onlyGovernment
    whenNotPaused
{
    require(
    !farmerRegistered[_wallet],
    "Farmer already registered"
    );
    require(
    bytes(_name).length > 0,
    "Name required"
    );

    require(
        bytes(_citizenshipNumber).length > 0,
        "Citizenship required"
    );

    require(
        bytes(_district).length > 0,
        "District required"
    );

    require(
        _wallet != address(0),
        "Invalid wallet"
    );


    farmerCount++;

    farmers[farmerCount] = Farmer({

    id: farmerCount,

    name: _name,

    citizenshipHash: keccak256(
        abi.encodePacked(_citizenshipNumber)
    ),

    district: _district,

    approved: false,

    selfVerified: false,

    approvedAt: 0,

    verifiedAt: 0,

    wallet: _wallet,

    exists: true

});
    

    farmerRegistered[_wallet] = true;
    farmerIdByWallet[_wallet] = farmerCount;


    emit FarmerRegistered(
        farmerCount,
        _wallet
    );
}
function approveFarmer(
    uint256 _farmerId
)
    public
    onlyGovernment
    whenNotPaused
{

    require(
        farmers[_farmerId].exists,
        "Farmer does not exist"
    );


    farmers[_farmerId].approved = true;
    farmers[_farmerId].approvedAt = block.timestamp;


    emit FarmerApproved(_farmerId);
}
function getFarmer(
    uint256 _farmerId
)
    public
    view
    returns(Farmer memory)
{

    require(
        farmers[_farmerId].exists,
        "Farmer does not exist"
    );


    return farmers[_farmerId];
}

function addGovernment(address _account) public onlyOwner whenNotPaused {
    require(_account != address(0), "Invalid address");
    require(!government[_account], "Already government");

    government[_account] = true;
    emit GovernmentAdded(_account);
}

function removeGovernment(address _account) public onlyOwner whenNotPaused {
    require(_account != address(0), "Invalid address");
    require(government[_account], "Not a government account");
    require(_account != owner, "Cannot remove owner");

    government[_account] = false;
    emit GovernmentRemoved(_account);
}

function addSupplier(address _supplier) public onlyGovernment whenNotPaused {
    require(_supplier != address(0), "Invalid supplier");
    require(!suppliers[_supplier], "Supplier already exists");

    suppliers[_supplier] = true;
    emit SupplierAdded(_supplier);
}

function removeSupplier(address _supplier) public onlyGovernment whenNotPaused {
    require(_supplier != address(0), "Invalid supplier");
    require(suppliers[_supplier], "Supplier not found");

    suppliers[_supplier] = false;
    emit SupplierRemoved(_supplier);
}

function pause() public onlyOwner {
    require(!paused, "Already paused");
    paused = true;
    emit Paused(msg.sender);
}

function unpause() public onlyOwner {
    require(paused, "Already unpaused");
    paused = false;
    emit Unpaused(msg.sender);
}

function farmerSelfVerify(uint256 _farmerId, string memory _citizenshipNumber)
    public
    whenNotPaused
{
    require(_farmerId > 0 && _farmerId <= farmerCount, "Invalid farmer ID");
    Farmer storage farmerItem = farmers[_farmerId];
    require(farmerItem.exists, "Farmer does not exist");
    require(msg.sender == farmerItem.wallet, "Only farmer wallet can verify");
    require(!farmerItem.selfVerified, "Already verified");
    require(
        keccak256(abi.encodePacked(_citizenshipNumber)) == farmerItem.citizenshipHash,
        "Verification failed"
    );

    farmerItem.selfVerified = true;
    farmerItem.verifiedAt = block.timestamp;
    emit FarmerSelfVerified(_farmerId, msg.sender);
}

function addFarmerHistory(uint256 _farmerId, string memory _note)
    public
    onlyGovernment
    whenNotPaused
{
    require(_farmerId > 0 && _farmerId <= farmerCount, "Invalid farmer ID");
    require(bytes(_note).length > 0, "Note required");

    farmerHistory[_farmerId].push(_note);
    emit FarmerHistoryAdded(_farmerId, _note);
}

function getFarmerHistory(uint256 _farmerId)
    public
    view
    returns (string[] memory)
{
    require(_farmerId > 0 && _farmerId <= farmerCount, "Invalid farmer ID");
    return farmerHistory[_farmerId];
}

function getSupplierEquipments(address _supplier)
    public
    view
    returns (uint256[] memory)
{
    require(_supplier != address(0), "Invalid supplier");
    return supplierEquipments[_supplier];
}

function addEquipment(
    string memory _name,
    uint256 _stock,
    address _supplier
)
    public
    onlyGovernment
    whenNotPaused
{
    require(
        _supplier != address(0),
        "Supplier required"
    );
    require(
        suppliers[_supplier],
        "Supplier not registered"
    );
    require(
    bytes(_name).length > 0,
    "Equipment name required"
);


    equipmentCount++;


    equipments[equipmentCount] = Equipment({

        id: equipmentCount,

        name: _name,

        stock: _stock,

        supplier: _supplier,

        exists: true

    });

    supplierEquipments[_supplier].push(equipmentCount);

    emit EquipmentAdded(
        equipmentCount,
        _name,
        _supplier
    );
}
function updateEquipmentStock(
    uint256 _equipmentId,
    uint256 _quantity
)
    public
    onlyGovernment
    whenNotPaused
{

    require(
        equipments[_equipmentId].exists,
        "Equipment does not exist"
    );


    equipments[_equipmentId].stock += _quantity;
    emit EquipmentStockUpdated(
    _equipmentId,
    equipments[_equipmentId].stock
);

}
function getEquipment(
    uint256 _equipmentId
)
    public
    view
    returns(Equipment memory)
{

    require(
        equipments[_equipmentId].exists,
        "Equipment does not exist"
    );


    return equipments[_equipmentId];

}
function createSubsidy(
    string memory _title,
    uint256 _amount,
    uint256 _budget
)
    public
    onlyGovernment
    whenNotPaused
{
    require(bytes(_title).length > 0, "Title required");
    require(_amount > 0, "Amount must be greater than zero");
    require(_budget >= _amount, "Budget must be at least amount");

    subsidyCount++;

    subsidies[subsidyCount] = Subsidy({
        id: subsidyCount,
        title: _title,
        amount: _amount,
        budget: _budget,
        spent: 0,
        active: true
    });

    emit SubsidyCreated(subsidyCount, _title);
}
function setSubsidyStatus(
    uint256 _subsidyId,
    bool _active
)
    public
    onlyGovernment
    whenNotPaused
{
    require(_subsidyId > 0 && _subsidyId <= subsidyCount, "Invalid subsidy ID");

    subsidies[_subsidyId].active = _active;
}
function getSubsidy(
    uint256 _subsidyId
)
    public
    view
    returns (Subsidy memory)
{
    require(_subsidyId > 0 && _subsidyId <= subsidyCount, "Invalid subsidy ID");

    return subsidies[_subsidyId];
}

function applyForSubsidy(uint256 _subsidyId) public whenNotPaused {

    uint256 farmerId = farmerIdByWallet[msg.sender];

    require(farmerId != 0, "Farmer not registered");

    require(
        farmers[farmerId].approved,
        "Farmer is not approved"
    );

    require(
        _subsidyId > 0 && _subsidyId <= subsidyCount,
        "Invalid subsidy"
    );

    require(
        subsidies[_subsidyId].active,
        "Subsidy is not active"
    );

    require(
        !hasApplied[farmerId][_subsidyId],
        "Already applied"
    );

    applicationCount++;

    applications[applicationCount] = Application({

    id: applicationCount,

    farmerId: farmerId,

    subsidyId: _subsidyId,

    appliedAt: block.timestamp,

    status: Status.Pending,

    claimed: false

});

    hasApplied[farmerId][_subsidyId] = true;
    farmerApplications[farmerId].push(applicationCount);

    emit SubsidyApplied(applicationCount, farmerId);
}

function getApplication(
    uint256 _applicationId
)
    public
    view
    returns (Application memory)
{
    require(
        _applicationId > 0 &&
        _applicationId <= applicationCount,
        "Invalid application"
    );

    return applications[_applicationId];
}

function approveApplication(uint256 _applicationId)
    public
    onlyGovernment
    whenNotPaused
{
    require(
        _applicationId > 0 &&
        _applicationId <= applicationCount,
        "Invalid application"
    );

    Application storage application = applications[_applicationId];

    require(
        application.status == Status.Pending,
        "Application already processed"
    );

    Subsidy storage subsidy = subsidies[application.subsidyId];
    require(
        subsidy.spent + subsidy.amount <= subsidy.budget,
        "Subsidy budget exceeded"
    );

    application.status = Status.Approved;
    subsidy.spent += subsidy.amount;

    emit SubsidyApproved(_applicationId);
}

function isApplicationApproved(uint256 _applicationId)
    public
    view
    returns (bool)
{
    require(
        _applicationId > 0 &&
        _applicationId <= applicationCount,
        "Invalid application"
    );

    return applications[_applicationId].status == Status.Approved;
}
function distributeEquipment(
    uint256 _applicationId,
    uint256 _equipmentId,
    uint256 _quantity
)
    public
    onlyGovernment
    whenNotPaused
{
    require(
        _applicationId > 0 &&
        _applicationId <= applicationCount,
        "Invalid application"
    );

    require(
        _equipmentId > 0 &&
        _equipmentId <= equipmentCount,
        "Invalid equipment"
    );

    require(_quantity > 0, "Quantity must be greater than zero");

    Application storage application = applications[_applicationId];
    require(
    application.status == Status.Approved,
    "Application not approved"
);

require(
    farmers[application.farmerId].approved,
    "Farmer not approved"
);

require(
    !application.claimed,
    "Equipment already claimed"
);

    Equipment storage equipment = equipments[_equipmentId];

    require(
        equipment.stock >= _quantity,
        "Insufficient stock"
    );

    // Reduce equipment stock
    equipment.stock -= _quantity;

    // Mark application as claimed
    application.claimed = true;

    // Create distribution record
    distributionCount++;

    distributions[distributionCount] = Distribution({
        id: distributionCount,
        farmerId: application.farmerId,
        equipmentId: _equipmentId,
        quantity: _quantity,
        timestamp: block.timestamp
        
    });
    farmerDistributions[application.farmerId]
    .push(distributionCount);

    emit EquipmentDistributed(
        distributionCount,
        application.farmerId,
        _equipmentId
    );
}
function getDistribution(
    uint256 _distributionId
)
    public
    view
    returns (Distribution memory)
{
    require(
        _distributionId > 0 &&
        _distributionId <= distributionCount,
        "Invalid distribution"
    );

    return distributions[_distributionId];
}

function transferOwnership(address _newOwner)
    public
    onlyOwner
{
    require(
        _newOwner != address(0),
        "Invalid address"
    );

    pendingOwner = _newOwner;
}
function acceptOwnership()
    public
{
    require(
        msg.sender == pendingOwner,
        "Not the pending owner"
    );

    address oldOwner = owner;

    owner = pendingOwner;
    pendingOwner = address(0);

    emit OwnershipTransferred(
        oldOwner,
        owner
    );
}

function getTotalFarmers()
    public
    view
    returns (uint256)
{
    return farmerCount;
}

function getTotalEquipment()
    public
    view
    returns (uint256)
{
    return equipmentCount;
}

function getTotalSubsidies()
    public
    view
    returns (uint256)
{
    return subsidyCount;
}

function getTotalApplications()
    public
    view
    returns (uint256)
{
    return applicationCount;
}

function getTotalDistributions()
    public
    view
    returns (uint256)
{
    return distributionCount;
}

function getFarmerApplications(uint256 _farmerId)
    public
    view
    returns (uint256[] memory)
{
    return farmerApplications[_farmerId];
}

function getFarmerDistributions(uint256 _farmerId)
    public
    view
    returns (uint256[] memory)
{
    return farmerDistributions[_farmerId];
}

}