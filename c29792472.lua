--見えざる招き手
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上有「不可见之手」怪兽存在，对方把魔法·陷阱卡发动时才能发动。那个发动无效并破坏。那之后，可以把破坏的魔法·陷阱卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化卡片效果：注册①效果（发动反击陷阱，对方发动魔法·陷阱卡时将其无效并破坏，随后可选将其盖放到自己场上）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上有「不可见之手」怪兽存在，对方把魔法·陷阱卡发动时才能发动。那个发动无效并破坏。那之后，可以把破坏的魔法·陷阱卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选自己场上表侧表示的「不可见之手」怪兽（字段 0x1d3）。
function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x1d3)
end
-- 发动条件函数：校验对方发动魔法·陷阱卡且该连锁可被无效，同时自己怪兽区存在表侧表示的「不可见之手」怪兽。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 校验发动连锁的玩家不是自己（rp~=tp）、连锁效果为魔法·陷阱卡的发动且可被发动无效。【静态分析 YGO104 核查：非真实缺陷/风格建议】ocgcore processor.cpp:4286 中 EVENT_CHAINING 的 triggering_player 恒为 0 或 1，不可能为 PLAYER_NONE，故此处 rp~=tp 与 rp==1-tp 等价；不过按防御性编码规范仍建议写作 rp==1-tp。
	return rp~=tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
		-- 校验自己怪兽区至少存在1只表侧表示的「不可见之手」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end
-- 目标与操作信息函数：反击陷阱本身无额外发动条件检查（chk==0 直接返回 true），登记无效发动及（满足条件时）破坏的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记使对方魔法·陷阱卡的发动无效的操作信息（CHAIN 连锁对象 eg，数量 1）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 当对方发动的魔法·陷阱卡可被破坏且与该效果有关联时，登记破坏该卡的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果处理函数：先使对方的发动无效；若无效成功且该卡仍与连锁有关联并被效果破坏至非手卡/卡组/里侧除外区且不受王家长眠之谷限制，则可在满足盖放条件时选择将其盖放到自己场上。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 使对方连锁的魔法·陷阱卡的发动无效；若未能成功无效则直接终止后续处理。
	if not Duel.NegateActivation(ev) then return end
	-- 校验被无效的魔法·陷阱卡仍与该连锁有关联，并以效果破坏该卡且确认实际破坏成功。
	if rc:IsRelateToChain(ev) and Duel.Destroy(eg,REASON_EFFECT)~=0
		and not (rc:IsLocation(LOCATION_HAND+LOCATION_DECK) or rc:IsLocation(LOCATION_REMOVED) and rc:IsFacedown())
		-- 通过 aux.NecroValleyFilter 校验目标卡（如在墓地）未被王家长眠之谷等效果限制移动/盖放。
		and aux.NecroValleyFilter()(rc) then
		-- 校验盖放位置条件：场地魔法不占用通常魔陷格，非场地魔陷则需自己魔陷区至少有1个空位。
		if (rc:IsType(TYPE_FIELD) or Duel.GetLocationCount(tp,LOCATION_SZONE)>0)
			-- 校验该卡可无视格子限制被盖放（isSSetable(true)），并询问自己是否选择盖放。
			and rc:IsSSetable(true) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否盖放？"
			-- 插入效果中断点，使破坏与盖放视为不同时处理。
			Duel.BreakEffect()
			-- 将被破坏的魔法·陷阱卡盖放到自己场上。
			Duel.SSet(tp,rc)
		end
	end
end
