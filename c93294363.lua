--見えざる誘い手
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上有「不可见之手」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，可以把破坏的怪兽在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡片「不可见之诱引手」的效果：注册①的发动无效并破坏、那之后可特殊召唤的反击陷阱发动效果 e1。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上有「不可见之手」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，可以把破坏的怪兽在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数 cfilter1：判断卡片是否为表侧表示的「不可见之手」（0x1d3）字段卡。
function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x1d3)
end
-- 定义发动条件函数 condition：检查连锁中的对方怪兽效果是否可被无效且自己场上存在表侧表示「不可见之手」怪兽。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动者是否为对方（rp~=tp）、发动的是否为怪兽效果以及连锁 ev 能否被无效。注：静态分析 YGO104 提示改用 rp==1-tp，但经核对 ocgcore（processor.cpp:4286），EVENT_CHAINING 传入的 rp 为触发玩家 triggering_player，恒为 0 或 1 不会是 PLAYER_NONE，故此处属误报/防御性编码风格建议，运行时两者等价。
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		-- 检查自己主要怪兽区或额外怪兽区是否存在至少1只表侧表示的「不可见之手」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义发动处理target函数：无需额外发动条件检测（chk==0 直接返回 true），并登记使发动无效（及满足条件时破坏）的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁0的操作信息：声明本次效果会尝试使 eg 对应的发动无效（CATEGORY_NEGATE）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若触发效果的卡可被破坏且仍与该效果有联系，则登记破坏 eg 的操作信息（CATEGORY_DESTROY）。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 定义效果处理函数 activate：先将对方怪兽效果发动无效，再破坏该卡；若破坏成功且满足离场位置、王谷及特殊召唤条件，则可选择将其在自己场上表侧表示特殊召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 执行使连锁 ev 的发动无效；若未能成功无效则直接终止后续处理。
	if not Duel.NegateActivation(ev) then return end
	-- 确认发动效果的卡 rc 与连锁 ev 仍有联系后，将其作为效果破坏（REASON_EFFECT）；破坏成功数量不为0才继续后续特召判断。
	if rc:IsRelateToChain(ev) and Duel.Destroy(eg,REASON_EFFECT)~=0
		and not (rc:IsLocation(LOCATION_HAND+LOCATION_DECK) or rc:IsLocation(LOCATION_REMOVED) and rc:IsFacedown())
		-- 通过 aux.NecroValleyFilter() 校验 rc 不受王家长眠之谷限制影响（针对从墓地等处特殊召唤的场合）。
		and aux.NecroValleyFilter()(rc) then
		-- 判断 rc 为怪兽卡；若不在额外卡组（如在墓地或表侧除外区），则要求自己主要怪兽区有可用空位。
		if rc:IsType(TYPE_MONSTER) and (not rc:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 或者若 rc 在额外卡组，则要求其为表侧表示（灵摆怪兽）且自己有可用额外卡组特召位置（额外怪兽区或链接端，符合官方裁定 cid=21940）。
			or rc:IsLocation(LOCATION_EXTRA) and rc:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,rc)>0)
			and rc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 询问控制者 tp 是否发动「那之后，可以把破坏的怪兽在自己场上特殊召唤」的任意处理。
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否特殊召唤？"
			-- 调用 Duel.BreakEffect() 中断效果，使「无效并破坏」与「特殊召唤」视为不同时处理（符合官方裁定 cid=21940）。
			Duel.BreakEffect()
			-- 将破坏的怪兽 rc 在自己场上表侧表示特殊召唤（不无视召唤条件与苏生限制）。
			Duel.SpecialSummon(rc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
