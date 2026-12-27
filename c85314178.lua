--祈りの女王－コスモクイーン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：场地魔法卡发动的场合才能发动。这张卡从手卡守备表示特殊召唤。
-- ②：可以以场地区域1张表侧表示卡为对象，那个控制者对应的以下效果发动。
-- ●自己：作为对象的卡破坏，和破坏的卡卡名不同的1张场地魔法卡从卡组加入手卡。
-- ●对方：作为对象的卡的效果直到回合结束时无效，从卡组把1张场地魔法卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册①效果（场地魔法发动场合从手卡守备表示特招）与②效果（以场地区域1张表侧表示卡为对象按控制者执行破坏检索或无效检索）
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：场地魔法卡发动的场合才能发动。这张卡从手卡守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：可以以场地区域1张表侧表示卡为对象，那个控制者对应的以下效果发动。●自己：作为对象的卡破坏，和破坏的卡卡名不同的1张场地魔法卡从卡组加入手卡。●对方：作为对象的卡的效果直到回合结束时无效，从卡组把1张场地魔法卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DISABLE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：发动的连锁效果类型为魔法陷阱发动（EFFECT_TYPE_ACTIVATE）且卡片类型为场地魔法（TYPE_FIELD）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_FIELD)
end
-- ①效果的 Target 回调：检测自己怪兽区域有空位且手卡的这张卡可以特殊召唤，并设置操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 【脚本缺陷（YGO311）】关联效果 s.spop 仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤，但此处 IsCanBeSpecialSummoned 省略了第6参数 sumpos（默认 POS_FACEUP，即表侧攻击表示），在禁止守备表示特殊召唤等封锁效果下可能导致发动条件误判（能发动却在效果处理时无法特殊召唤）；应显式传入 POS_FACEUP_DEFENSE
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的操作信息：将手卡的这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的 Operation 回调：若这张卡仍与效果有联系，则以表侧守备表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡自身以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果的过滤函数：若对象控制者为对方则需为可无效的表侧表示卡且卡组存在任意场地魔法；若为自己则需卡组存在与该卡卡名不同的场地魔法
function s.desfilter(c,tp)
	local code=c:GetCode()
	if c:IsControler(1-tp) then code=nil end
	-- 根据对象控制者区分判定：对方场地卡要求表侧且可无效并可检索任意场地魔法；自己场地卡要求可检索不同卡名的场地魔法
	return c:IsControler(1-tp) and aux.NegateAnyFilter(c) and c:IsFaceup() and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,nil) or c:IsControler(tp) and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
-- 检索过滤函数：判定是否为场地魔法、可加入手卡，且在指定 code 时卡名与该 code 不同
function s.thfilter(c,code)
	return c:IsType(TYPE_FIELD) and c:IsAbleToHand() and (not code or not c:IsCode(code))
end
-- ②效果的 Target 回调：选择双方场地区域1张满足条件的表侧表示卡为对象，并按控制者设置破坏或无效及检索的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检测时确认双方场地区域存在至少1张可作为对象的满足 s.desfilter 条件的卡片
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_FZONE,LOCATION_FZONE,1,nil,tp) end
	-- 向己方玩家发送选择提示「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场地区域选择1张满足条件的卡作为对象并获取该卡
	local tc=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_FZONE,LOCATION_FZONE,1,1,nil,tp):GetFirst()
	if tc:IsControler(tp) then
		-- 当对象控制者为自己时，设置操作信息：将该对象卡破坏
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	else
		-- 当对象控制者为对方时，设置操作信息：将该对象卡的效果无效
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,tc,1,0,0)
	end
	-- 设置操作信息：从自己卡组把1张场地魔法卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的 Operation 回调：若对象仍在联系中，按控制者执行破坏后检索不同名场地魔法，或无效至回合结束并检索场地魔法
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的场地区域对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local code=tc:GetCode()
		if tc:IsControler(tp) then
			-- ●自己：将作为对象的卡以效果破坏，破坏成功时继续检索
			if Duel.Destroy(tc,REASON_EFFECT)>0 then
				-- 从自己卡组选择1张与被破坏卡片原本卡名不同的场地魔法卡
				local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,code)
				if g:GetCount()>0 then
					-- 将选中的场地魔法卡加入手卡
					Duel.SendtoHand(g,nil,REASON_EFFECT)
					-- 向对方展示加入手卡的场地魔法卡
					Duel.ConfirmCards(1-tp,g)
				end
			end
		elseif tc:IsFaceup() and tc:IsCanBeDisabledByEffect(e) then
			-- 使与对方该场地区域对象卡有关的已发动连锁效果无效化（重置条件包含变里侧）
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- ●对方：作为对象的卡的效果直到回合结束时无效，
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
			-- 手动刷新场上卡片的无效状态以确保后续处理即时生效
			Duel.AdjustInstantly()
			-- 从自己卡组选择1张任意场地魔法卡（不排除对象卡名）
			local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,nil)
			if g:GetCount()>0 then
				-- 将选中的场地魔法卡加入手卡
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				-- 向对方展示加入手卡的场地魔法卡
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
