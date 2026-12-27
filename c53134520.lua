--幻魔の召喚神
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡解放才能发动。「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中1只从自己的卡组·墓地加入手卡。那之后，可以把攻击力和守备力的数值相同的1只炎族·雷族·恶魔族的10星怪兽从手卡无视召唤条件特殊召唤。这个效果特殊召唤的怪兽在这个回合不能直接攻击。
-- ②：把墓地的这张卡除外才能发动。从卡组把1张「次元融合杀」加入手卡。
local s,id,o=GetID()
-- 初始化脚本：记录相关卡名列表，并注册①解放自身检索/回收三幻魔并可选特召10星攻守相同怪兽的起动效果，以及②墓地除外检索「次元融合杀」的起动效果
function s.initial_effect(c)
	-- 在卡片信息中记录记载了「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的卡名
	aux.AddCodeList(c,6007213,32491822,69890967)
	-- ①：把这张卡解放才能发动。「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中1只从自己的卡组·墓地加入手卡。那之后，可以把攻击力和守备力的数值相同的1只炎族·雷族·恶魔族的10星怪兽从手卡无视召唤条件特殊召唤。这个效果特殊召唤的怪兽在这个回合不能直接攻击。【缺陷/YGO384】结算时从混合区域选卡未使用 aux.NecroValleyFilter，王家长眠之谷适用时可能违规回收墓地卡，详见第49行注释。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从卡组把1张「次元融合杀」加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索「次元融合杀」"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 使用通用代价函数 aux.bfgcost，将墓地的这张卡本身作为代价除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg2)
	e2:SetOperation(s.thop2)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查并把这张卡自身解放
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	-- 将这张卡自身作为代价解放
	Duel.Release(c,REASON_COST)
end
-- 检索/回收过滤条件：卡名为「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」之一且能加入手卡
function s.thfilter(c)
	return c:IsCode(6007213,32491822,69890967) and c:IsAbleToHand()
end
-- 特召过滤条件：原攻击力与原守备力均非负且数值相同，为炎族·雷族·恶魔族的10星怪兽，且能无视召唤条件特殊召唤
function s.spfilter(c,e,tp)
	local atk=c:GetTextAttack()
	local def=c:GetTextDefense()
	return atk>=0 and def>=0 and atk==def and c:IsRace(RACE_FIEND+RACE_PYRO+RACE_THUNDER) and c:IsLevel(10) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果的目标检查函数：检查卡组·墓地是否有可加入手卡的三幻魔，并登记加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己的卡组·墓地是否存在至少1只满足条件的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 登记当前连锁的操作信息：预计从自己的卡组·墓地把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的处理函数：选1只三幻魔加入手卡后，可选从手卡无视召唤条件特召1只符合条件的10星怪兽并赋予本回合不能直接攻击的限制
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己提示「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己的卡组·墓地选择1只符合条件的三幻魔；【真实脚本缺陷/YGO384】此处为含 LOCATION_GRAVE 的混合区域（LOCATION_DECK+LOCATION_GRAVE）非取对象结算，但未用 aux.NecroValleyFilter(s.thfilter) 包裹。由于王家长眠之谷的自动无效仅针对参数严格等于 LOCATION_GRAVE 的情况，混合区结算时若不手动过滤，王家长眠之谷在场时仍可非法从墓地回收三幻魔。应改为 aux.NecroValleyFilter(s.thfilter)。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	-- 确认选到了卡，并将其作为效果加入手卡成功
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 向对方确认加入手卡的三幻魔
		Duel.ConfirmCards(1-tp,g)
		-- 洗切自己的手卡
		Duel.ShuffleHand(tp)
		-- 检查手卡是否存在可特召的符合条件怪兽，且自己怪兽区有空位
		if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) and Duel.GetMZoneCount(tp)>0
			-- 询问玩家是否要继续进行特殊召唤
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否要特殊召唤？"
			-- 从手卡选择1只符合条件的怪兽
			local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
			-- 以分步特殊召唤方式无视召唤条件将该怪兽以表侧表示特殊召唤到自己场上
			if Duel.SpecialSummonStep(sc,0,tp,tp,true,false,POS_FACEUP) then
				-- 这个效果特殊召唤的怪兽在这个回合不能直接攻击
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				sc:RegisterEffect(e1)
				-- 完成分步特殊召唤流程并触发相关时点
				Duel.SpecialSummonComplete()
			end
		end
	end
end
-- ②效果的检索过滤条件：卡名为「次元融合杀」且能加入手卡
function s.thfilter2(c)
	return c:IsCode(89190953) and c:IsAbleToHand()
end
-- ②效果的目标检查函数：检查卡组是否有「次元融合杀」并登记检索操作信息
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可加入手卡的「次元融合杀」
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组选择1张「次元融合杀」加入手卡并向对方确认
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己提示「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张「次元融合杀」
	local g=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「次元融合杀」作为效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的「次元融合杀」
		Duel.ConfirmCards(1-tp,g)
	end
end
