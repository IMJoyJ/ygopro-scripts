--歌氷麗月
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从手卡把1只4星以下的天使族·魔法师族·鸟兽族·兽战士族怪兽特殊召唤，把这张卡装备。那之后，可以让场上的龙族怪兽全部回到持有者手卡。
-- ②：魔法与陷阱区域的表侧表示的这张卡被送去墓地的回合的结束阶段才能发动。从卡组把1张「融合」魔法卡或者1只「寄生融合虫」加入手卡。
function c39049051.initial_effect(c)
	-- ①：从手卡把1只4星以下的天使族·魔法师族·鸟兽族·兽战士族怪兽特殊召唤，把这张卡装备。那之后，可以让场上的龙族怪兽全部回到持有者手卡
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,39049051)
	e1:SetTarget(c39049051.target)
	e1:SetOperation(c39049051.activate)
	c:RegisterEffect(e1)
	-- 为②效果登记触发标记：当位于魔陷区表侧表示的这张卡被送去墓地时，不入连锁地记录本回合内可发动②效果的状态
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c39049051.regcon)
	e2:SetOperation(c39049051.regop)
	c:RegisterEffect(e2)
	-- ②：魔法与陷阱区域的表侧表示的这张卡被送去墓地的回合的结束阶段才能发动。从卡组把1张「融合」魔法卡或者1只「寄生融合虫」加入手卡
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,39049052)
	e3:SetCondition(c39049051.thcon)
	e3:SetTarget(c39049051.thtg)
	e3:SetOperation(c39049051.thop)
	c:RegisterEffect(e3)
end
-- 特殊召唤怪兽筛选函数：种族为天使·魔法师·鸟兽·兽战士族之一、等级4以下且能被本效果特殊召唤的怪兽
function c39049051.spfilter(c,e,tp)
	return c:IsRace(RACE_FAIRY+RACE_SPELLCASTER+RACE_WINDBEAST+RACE_BEASTWARRIOR) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e1的Target回调：检查怪兽区空位和手卡可特召怪兽，并声明特殊召唤与装备的操作信息
function c39049051.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方主要怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡是否存在至少1只满足 spfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(c39049051.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从己方手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 设置操作信息：将本卡自身作为装备操作对象（此处参数位置写为 LOCATION_HAND，属于常规操作信息记录）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,tp,LOCATION_HAND)
end
-- 装备限制判定：这张卡只能装备给效果的 Owner（即所特召的怪兽）
function c39049051.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 龙族怪兽筛选函数：表侧表示、种族为龙族且可以回到手卡的怪兽
function c39049051.drfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsFaceup() and c:IsAbleToHand()
end
-- e1的Operation回调：从手卡特殊召唤符合条件的怪兽并将本卡装备给它，随后玩家可选择将场上所有表侧龙族怪兽弹回持有者手卡
function c39049051.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方玩家从手卡选择1只满足 spfilter 条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c39049051.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 获取所选怪兽并以表侧表示特殊召唤到己方场上，确认特召成功
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 将本卡作为装备卡装备给刚才特殊召唤的怪兽
		Duel.Equip(tp,c,tc)
		-- 给本卡赋予装备限制效果（仅允许装备给刚才特殊召唤的怪兽）
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c39049051.eqlimit)
		c:RegisterEffect(e1)
		-- 获取双方怪兽区域所有满足 drfilter 条件（表侧表示、龙族、可回手卡）的怪兽组
		local hg=Duel.GetMatchingGroup(c39049051.drfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 若存在可弹回的龙族怪兽，则弹窗询问玩家是否把它们全部回到持有者手卡
		if hg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(39049051,2)) then  --"是否把龙族怪兽全部回到持有者手卡？"
			-- 中断当前处理，使弹回龙族怪兽与前面的特召及装备视为不同时处理
			Duel.BreakEffect()
			-- 【轻微缺陷 YGO402】将场上表侧表示的龙族怪兽全部以效果原因回到持有者手卡；此处调用了 Duel.SendtoHand，但 e1:SetCategory 未包含 CATEGORY_TOHAND（也未设对应的 SetOperationInfo），因「那之后，可以让…」属处理时可选分支，常规对局影响不大，但在需要预检回手卡分类的效果/判定中可能漏识别，建议在 e1:SetCategory 中补充 CATEGORY_TOHAND
			Duel.SendtoHand(hg,nil,REASON_EFFECT)
		end
	end
end
-- e2的Condition回调：确认本卡送去墓地前的位置是魔法与陷阱区域且为表侧表示
function c39049051.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_SZONE) and e:GetHandler():IsPreviousPosition(POS_FACEUP)
end
-- e2的Operation回调：为本卡注册持续至本回合结束阶段的标识效果，供结束阶段的②效果检测
function c39049051.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(39049051,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 检索筛选函数：「融合」魔法卡（0x46 字段且为魔法卡）或「寄生融合虫」（6205579），且可以加入手卡
function c39049051.thfilter(c)
	return (c:IsSetCard(0x46) and c:IsType(TYPE_SPELL) or c:IsCode(6205579)) and c:IsAbleToHand()
end
-- e3的Condition回调：检查本卡是否带有本回合从魔陷区表侧送去墓地的标识效果
function c39049051.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(39049051)>0
end
-- e3的Target回调：确认卡组存在可检索卡片，并设置从卡组加入手卡的操作信息
function c39049051.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方卡组是否存在至少1张满足 thfilter 条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c39049051.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从己方卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- e3的Operation回调：从己方卡组选择1张「融合」魔法卡或「寄生融合虫」加入手卡并向对方展示确认
function c39049051.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择提示信息：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方玩家从卡组选择1张满足 thfilter 条件的卡
	local g=Duel.SelectMatchingCard(tp,c39049051.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选择的卡片以效果原因加入己方手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚才加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
