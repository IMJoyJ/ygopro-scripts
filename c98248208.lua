--暗黒海龍－ドライアグル
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在，自己的场上·墓地·除外状态的10星怪兽是3只以上的场合才能发动。这张卡特殊召唤。
-- ②：这张卡特殊召唤的场合，把自己卡组最上面的卡送去墓地才能发动。这张卡的攻击力上升500。那之后，送去墓地的卡是怪兽的场合，给与对方1000伤害。不是的场合，可以把自己卡组最上面的卡送去墓地。
local s,id,o=GetID()
-- 注册暗黑海龙-魔三角水龙的初始效果：①手卡特召自身；②特召成功时堆墓1张卡并提升攻击力及追加伤害或堆墓。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡在手卡存在，自己的场上·墓地·除外状态的10星怪兽是3只以上的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡特殊召唤的场合，把自己卡组最上面的卡送去墓地才能发动。这张卡的攻击力上升500。那之后，送去墓地的卡是怪兽的场合，给与对方1000伤害。不是的场合，可以把自己卡组最上面的卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"送去墓地发动"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DAMAGE+CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	-- 【严重真实脚本缺陷 / YGO324】复制粘贴变量名错误：正在配置 ② 效果 e2 时，误写成了 e1:SetCountLimit(1,id+o)。这会产生两个严重后果：1) 覆盖了已完成注册的 ① 效果 e1 原先的次数限制代码（从 id 变成 id+o）；2) ② 效果 e2 完全没有任何 1 回合 1 次限制，导致同一回合内只要反复特殊召唤就能无限次发动 ② 效果（堆墓、加攻、给予1000伤害），严重违反卡文“这个卡名的①②的效果1回合各能使用1次”。应改为 e2:SetCountLimit(1,id+o)。
	e1:SetCountLimit(1,id+o)
	e2:SetCost(s.atkcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 定义计数过滤函数：表侧表示（场上/除外区或墓地）且等级为10的卡。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsLevel(10)
end
-- 定义①效果的发动条件：检查自己场上·墓地·除外状态的10星怪兽数量是否达到3只以上。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 在自己怪兽区、墓地和除外区检索满足条件的10星怪兽，确认至少存在3只。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,3,nil)
end
-- 定义①效果的发动检查函数：检查怪兽区有空位且自身可被特殊召唤，并登记特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区有空位且这张卡可以被效果特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记本效果将特殊召唤这张卡（1张）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义①效果的处理函数：若自身仍与效果保持联系，则从手卡表侧特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从手卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的代价函数：将自己卡组最上方1张卡作为代价送去墓地，并根据该卡是否为怪兽设置标签（100或200）。
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以作为代价把卡组最上面1张卡送去墓地。
	if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,1) end
	-- 将自己卡组最上面的1张卡以代价原因送去墓地。
	Duel.DiscardDeck(tp,1,REASON_COST)
	-- 获取刚刚被送去墓地的卡片组。
	local g=Duel.GetOperatedGroup()
	if g:GetFirst():IsType(TYPE_MONSTER) then
		e:SetLabel(100)
	else
		e:SetLabel(200)
	end
end
-- 定义②效果的发动检查与分类更新函数：根据代价送墓卡的种类标签动态设置效果分类（含伤害或含再堆墓）。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if e:GetLabel()==100 then
		e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DAMAGE)
	elseif e:GetLabel()==200 then
		e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	end
end
-- 定义②效果的处理函数：令自身攻击力上升500，且在攻守反转等效果未影响导致未能实际上升以外，按标签给予对方1000伤害或选发再堆墓1张卡。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力上升500。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			if e:GetLabel()==100 then
				-- 中断当前效果处理，使后续伤害与攻击力上升视为不同时处理。
				Duel.BreakEffect()
				-- 以效果原因给予对方1000点伤害。
				Duel.Damage(1-tp,1000,REASON_EFFECT)
			-- 若代价送墓的不是怪兽（标签200）、可以再次堆墓1张卡，且玩家选择“是”则继续执行。
			elseif e:GetLabel()==200 and Duel.IsPlayerCanDiscardDeck(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把卡组最上面的卡送去墓地？"
				-- 中断当前效果处理，使后续再次堆墓与攻击力上升视为不同时处理。
				Duel.BreakEffect()
				-- 以效果原因将自己卡组最上面的1张卡送去墓地。
				Duel.DiscardDeck(tp,1,REASON_EFFECT)
			end
		end
	end
end
