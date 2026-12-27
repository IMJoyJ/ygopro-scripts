--サイバーデーモン
-- 效果：
-- 自己的抽卡阶段开始时，若自己手卡为0张的场合，经过通常抽卡后可以再抽1张。自己的结束阶段时手卡有1张以上的场合，这张卡破坏。
function c59907935.initial_effect(c)
	-- 自己的抽卡阶段开始时，若自己手卡为0张的场合，记录标识效果（用于后续通常抽卡后判定再抽1张）
	local ge1=Effect.CreateEffect(c)
	ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_PHASE_START+PHASE_DRAW)
	ge1:SetOperation(c59907935.drchk)
	-- 将全局辅助效果ge1注册给玩家0（双方抽卡阶段开始时均会触发检测，内部通过ep区分玩家）
	Duel.RegisterEffect(ge1,0)
	-- 经过通常抽卡后可以再抽1张（注：脚本漏写了e1:SetCategory(CATEGORY_DRAW)，见第44行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59907935,0))  --"抽卡"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_DRAW)
	e1:SetCondition(c59907935.drcon)
	e1:SetTarget(c59907935.drtg)
	e1:SetOperation(c59907935.drop)
	c:RegisterEffect(e1)
	-- 自己的结束阶段时手卡有1张以上的场合，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(59907935,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCondition(c59907935.descon)
	e2:SetTarget(c59907935.destg)
	e2:SetOperation(c59907935.desop)
	c:RegisterEffect(e2)
end
-- 定义抽卡阶段开始时的检测函数drchk，检查当前回合玩家手卡是否为0并注册本回合标识
function c59907935.drchk(e,tp,eg,ep,ev,re,r,rp,c)
	-- 判断玩家ep当前手卡数量是否为0张
	if Duel.GetFieldGroupCount(ep,LOCATION_HAND,0)==0 then
		-- 为玩家ep注册卡号59907935的标识效果，持续至本回合结束阶段重置（标记其抽卡阶段开始时手卡为0）
		Duel.RegisterFlagEffect(ep,59907935,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 定义效果e1的发动条件函数drcon，判定是否满足通常抽卡后额外抽1张的触发条件
function c59907935.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定ep在本回合抽卡阶段开始时曾登记标识、ep是本卡控制者tp，且本次抽卡包含规则抽卡（即通常抽卡）
	return Duel.GetFlagEffect(ep,59907935)~=0 and ep==tp and r&REASON_RULE==REASON_RULE
end
-- 定义效果e1的target函数drtg，设定抽卡对象玩家、抽卡数量并声明抽卡操作信息
function c59907935.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 【真实缺陷 / YGO316】声明当前连锁包含抽1张卡的CATEGORY_DRAW操作信息；但效果e1初始化时完全漏写了e1:SetCategory(CATEGORY_DRAW)，可能导致依赖IsHasCategory(CATEGORY_DRAW)的效果检测或提示无法识别该效果属于抽卡分类。正确写法应在e1处补上e1:SetCategory(CATEGORY_DRAW)。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义效果e1的operation函数drop，执行让对象玩家抽卡的操作
function c59907935.drop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 从当前连锁信息中获取对象玩家p和对象参数（抽卡数量）d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p因效果原因抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 定义效果e2的发动条件函数descon，判定是否为自己结束阶段且手卡有1张以上
function c59907935.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是自己tp的回合且自己手卡数量大于0
	return Duel.GetTurnPlayer()==tp and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0
end
-- 定义效果e2的target函数destg，声明将自身破坏的操作信息
function c59907935.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁将这张卡自身作为破坏对象（CATEGORY_DESTROY，数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- 定义效果e2的operation函数desop，若自身仍与效果相关且表侧表示则将其破坏
function c59907935.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 以效果原因破坏这张卡自身
		Duel.Destroy(c,REASON_EFFECT)
	end
end
