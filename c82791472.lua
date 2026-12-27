--戦華の叛－呂奉
-- 效果：
-- 这张卡不能通常召唤。「战华之叛-吕奉」1回合1次在场上的「战华」怪兽之内攻击力最高的怪兽在自己场上存在的场合才能特殊召唤。
-- ①：双方的主要阶段才能发动1次。对方场上1只攻击力最高的怪兽破坏。这个效果发动的回合，自己不能把「战华」怪兽以外的怪兽效果发动。
-- ②：结束阶段，场上的攻击力最高的怪兽在对方场上存在的场合发动。这个控制权移给对方。
function c82791472.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 「战华之叛-吕奉」1回合1次在场上的「战华」怪兽之内攻击力最高的怪兽在自己场上存在的场合才能特殊召唤。（注：第16行e2缺少EFFECT_FLAG_CANNOT_DISABLE，详见id 3诊断说明）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	-- 【真实脚本缺陷 / YGO313】此固有特殊召唤手续效果e2仅设置了EFFECT_FLAG_UNCOPYABLE，缺少EFFECT_FLAG_CANNOT_DISABLE标志。经核查ocgcore/card.cpp第2531行card::set_special_summon_status：引擎要求EFFECT_SPSUMMON_PROC同时具备EFFECT_FLAG_CANNOT_DISABLE与EFFECT_FLAG_UNCOPYABLE才视为非效果特殊召唤手续（清空spsummon.reason_effect等字段），否则会被记录为效果/卡片特召且存在被无效化处理风险。正确写法：e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)。
	e2:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,82791472+EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(c82791472.spcon)
	c:RegisterEffect(e2)
	-- ①：双方的主要阶段才能发动1次。对方场上1只攻击力最高的怪兽破坏。这个效果发动的回合，自己不能把「战华」怪兽以外的怪兽效果发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(82791472,0))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMING_MAIN_END)
	e3:SetCost(c82791472.descost)
	e3:SetCondition(c82791472.descon)
	e3:SetTarget(c82791472.destg)
	e3:SetOperation(c82791472.desop)
	c:RegisterEffect(e3)
	-- ②：结束阶段，场上的攻击力最高的怪兽在对方场上存在的场合发动。这个控制权移给对方。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(82791472,1))
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCategory(CATEGORY_CONTROL)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c82791472.ctlcon)
	e4:SetTarget(c82791472.ctltg)
	e4:SetOperation(c82791472.ctlop)
	c:RegisterEffect(e4)
	-- 注册自定义活动计数器（代号82791472），用于记录本回合玩家是否发动过「战华」以外的怪兽效果，以实现①效果的发动前自肃检查。
	Duel.AddCustomActivityCounter(82791472,ACTIVITY_CHAIN,c82791472.chainfilter)
end
-- 定义活动计数器过滤函数：若发动的效果属于「战华」字段或不是怪兽效果则返回true（不计入违规计数），否则返回false（计入计数）。
function c82791472.chainfilter(re,tp,cid)
	local rc=re:GetHandler()
	return rc:IsSetCard(0x137) or not re:IsActiveType(TYPE_MONSTER)
end
-- 定义过滤函数：判断卡片是否为表侧表示的「战华」怪兽。
function c82791472.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x137)
end
-- 定义特殊召唤手续的发动条件函数spcon：检查自己场上有空怪兽格且场上表侧「战华」怪兽中攻击力最高者位于自己场上。
function c82791472.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区所有表侧表示的「战华」怪兽。
	local g=Duel.GetMatchingGroup(c82791472.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return false end
	local tg=g:GetMaxGroup(Card.GetAttack)
	-- 返回自己主要怪兽区是否有空位且攻击力最高的「战华」怪兽组中是否存在由自己控制的怪兽。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tg:IsExists(Card.IsControler,1,nil,tp)
end
-- 定义①效果的代价函数descost：发动前检查本回合是否未发动过「战华」以外的怪兽效果，发动后注册持续至回合结束的发动限制自肃。
function c82791472.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查条件：本回合自己通过自定义活动计数器82791472记录的「战华」以外怪兽效果发动次数必须为0。
	if chk==0 then return Duel.GetCustomActivityCount(82791472,tp,ACTIVITY_CHAIN)==0 end
	-- 这个效果发动的回合，自己不能把「战华」怪兽以外的怪兽效果发动。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c82791472.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合不能发动「战华」以外怪兽效果的限制效果注册给发动玩家tp。
	Duel.RegisterEffect(e1,tp)
end
-- 定义发动限制回调aclimit：禁止发动不属于「战华」字段的怪兽效果。
function c82791472.aclimit(e,re,tp)
	return not re:GetHandler():IsSetCard(0x137) and re:IsActiveType(TYPE_MONSTER)
end
-- 定义①效果的发动条件函数descon：限双方的主要阶段且自身持有「战华」字段时才能发动。
function c82791472.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前处于主要阶段且效果持有者自身属于「战华」字段。
	return Duel.IsMainPhase() and e:GetHandler():IsSetCard(0x137)
end
-- 定义①效果的对象/处理检查函数destg：检查对方场上存在表侧怪兽，并设置破坏操作信息（取对方攻击力最高的怪兽组、数量1）。
function c82791472.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查条件：对方怪兽区存在至少1只表侧表示的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区所有表侧表示的怪兽组。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local tg=g:GetMaxGroup(Card.GetAttack)
	-- 设置当前连锁的操作信息：预计破坏对方攻击力最高怪兽组中的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tg,1,0,0)
end
-- 定义①效果的处理函数desop：处理时重新获取对方表侧怪兽中攻击力最高的怪兽，若有多只并列最高则由tp选1只，将其破坏。
function c82791472.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区所有表侧表示的怪兽组。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	if #g>0 then
		local tg=g:GetMaxGroup(Card.GetAttack)
		if #tg>1 then
			-- 向玩家tp发送提示消息：“请选择要破坏的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 为玩家选择的怪兽sg播放被选中的提示动画。
			Duel.HintSelection(sg)
			-- 以效果破坏原因破坏玩家选中的怪兽sg。
			Duel.Destroy(sg,REASON_EFFECT)
		-- 若对方攻击力最高的怪兽只有1只，则直接以效果破坏原因将其破坏。
		else Duel.Destroy(tg,REASON_EFFECT) end
	end
end
-- 定义②效果的发动条件函数ctlcon：检查双方场上表侧怪兽中攻击力最高者是否存在于对方场上。
function c82791472.ctlcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区所有表侧表示的怪兽组。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return false end
	local tg=g:GetMaxGroup(Card.GetAttack)
	return tg:IsExists(Card.IsControler,1,nil,1-tp)
end
-- 定义②效果的检查函数ctltg：必发效果始终返回true，并设置转移自身控制权的操作信息。
function c82791472.ctltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：转移效果持有者自身（1张）的控制权。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,e:GetHandler(),1,0,0)
end
-- 定义②效果的处理函数ctlop：若自身仍与效果相关联，则将自身控制权移交给对方。
function c82791472.ctlop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡的控制权移交给对方玩家1-tp。
		Duel.GetControl(c,1-tp)
	end
end
