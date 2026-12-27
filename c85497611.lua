--オッドアイズ・ウィザード・ドラゴン
-- 效果：
-- ①：这张卡在手卡的场合，把自己场上1只暗属性怪兽解放才能发动。从手卡·卡组以及自己场上的表侧表示怪兽之中选1只「异色眼龙」送去墓地，这张卡特殊召唤。
-- ②：这张卡被对方破坏送去墓地的场合才能发动。从自己的卡组·墓地选「异色眼魔导龙」以外的1只「异色眼」怪兽特殊召唤。那之后，可以从卡组把1张「螺旋之强袭炸裂」加入手卡。
function c85497611.initial_effect(c)
	-- ①：这张卡在手卡的场合，把自己场上1只暗属性怪兽解放才能发动。从手卡·卡组以及自己场上的表侧表示怪兽之中选1只「异色眼龙」送去墓地，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85497611,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(c85497611.spcost)
	e1:SetTarget(c85497611.sptg)
	e1:SetOperation(c85497611.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被对方破坏送去墓地的场合才能发动。从自己的卡组·墓地选「异色眼魔导龙」以外的1只「异色眼」怪兽特殊召唤。那之后，可以从卡组把1张「螺旋之强袭炸裂」加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(85497611,1))  --"特殊召唤并检索"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	-- 【真实缺陷 / YGO366】误将 e2:SetCondition(c85497611.thcon) 写成了 e2:SetCost(c85497611.thcon)。thcon 仅接受 8 个参数且不含 chk 分支与代价支付，是纯发动条件函数；虽然 Lua 忽略多余的 chk 参数使其在常规发动检查时凑巧返回布尔值，但会导致 e2 缺少 Condition（依赖 GetCondition 的判定或跳过/复制 cost 的效果会绕过「被对方破坏送墓」的条件检查），且在支付代价阶段会被多余执行一次。应改为 e2:SetCondition(c85497611.thcon)。
	e2:SetCost(c85497611.thcon)
	e2:SetTarget(c85497611.thtg)
	e2:SetOperation(c85497611.thop)
	c:RegisterEffect(e2)
end
-- 解放代价过滤条件：检查暗属性怪兽解放后，己方手卡·卡组·己方表侧怪兽区是否仍存在可送墓的「异色眼龙」且能腾出怪兽区格子。
function c85497611.cfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_DARK)
		-- 确认排除将被解放的这张暗属性怪兽 c 后，己方手卡·卡组·己方场上仍存在满足 filter1 的「异色眼龙」。
		and Duel.IsExistingMatchingCard(c85497611.filter1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE,0,1,c,tp,c)
end
-- 「异色眼龙」过滤条件：构建包含该卡与已选解放怪兽 mc 的集合，校验其是否为手卡/卡组/表侧场上的「异色眼龙」、能否送墓，且这两张卡离场后己方怪兽区有空位。
function c85497611.filter1(c,tp,mc)
	local g=Group.FromCards(c)
	if mc then g:AddCard(mc) end
	-- 要求目标在手卡·卡组或场上表侧表示，卡号为「异色眼龙」（53025096），能够送去墓地，且与代价怪兽离场后自己怪兽区至少有1个空位。
	return (c:IsLocation(LOCATION_HAND+LOCATION_DECK) or c:IsFaceup()) and c:IsCode(53025096) and c:IsAbleToGrave() and Duel.GetMZoneCount(tp,g)>0
end
-- 定义①效果的发动代价：检查并选择解放自己场上1只满足 cfilter 的暗属性怪兽。
function c85497611.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时自己场上是否存在至少1只满足 cfilter 条件的暗属性怪兽可供解放。
	if chk==0 then return Duel.CheckReleaseGroup(tp,c85497611.cfilter,1,nil,tp) end
	-- 让控制者从自己场上选择1只满足 cfilter 条件的暗属性怪兽。
	local g=Duel.SelectReleaseGroup(tp,c85497611.cfilter,1,1,nil,tp)
	-- 将选择的暗属性怪兽作为代价解放。
	Duel.Release(g,REASON_COST)
end
-- 定义①效果的发动检查与操作信息：检查手卡的自身能否特殊召唤，并登记送墓与特殊召唤的操作信息。
function c85497611.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记从自己手卡·卡组·怪兽区将1张卡送去墓地的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_DECK)
	-- 登记将这张卡自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：从手卡·卡组·自己表侧怪兽区选1只「异色眼龙」送去墓地，若成功进入墓地且自身仍与效果有联系，则将自身特殊召唤。
function c85497611.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向控制者发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者从手卡·卡组·自己怪兽区选择1只满足 filter1 条件的「异色眼龙」。
	local g=Duel.SelectMatchingCard(tp,c85497611.filter1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE,0,1,1,nil,tp)
	-- 将所选卡送去墓地，确认其实际进入了墓地且这张卡自身仍与当前效果有联系。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_GRAVE) and c:IsRelateToEffect(e) then
		-- 将这张卡自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的发动条件函数：检查自身此前由自己控制、因破坏进入墓地且原因玩家为对方（注意：第 21 行误通过 SetCost 注册了此函数）。
function c85497611.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousControler(tp) and c:IsReason(REASON_DESTROY) and rp==1-tp
end
-- ②效果特召过滤条件：卡名含有「异色眼」（0x99）、不是「异色眼魔导龙」自身且可以被特殊召唤的怪兽。
function c85497611.spfilter(c,e,tp)
	return c:IsSetCard(0x99) and not c:IsCode(85497611) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的发动检查：确认自己怪兽区有空位且卡组·墓地存在满足 spfilter 的怪兽。
function c85497611.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组·墓地是否存在至少1只满足 spfilter 条件的「异色眼」怪兽。
		and Duel.IsExistingMatchingCard(c85497611.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记从自己卡组·墓地特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	-- 登记从自己卡组将1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果检索过滤条件：卡号为「螺旋之强袭炸裂」（82768499）且能够加入手卡的卡。
function c85497611.thfilter(c)
	return c:IsCode(82768499) and c:IsAbleToHand()
end
-- ②效果处理：若怪兽区有空位，从卡组·墓地（考虑王家长眠之谷限制）选1只其他「异色眼」怪兽特殊召唤；成功后可选从卡组检索1张「螺旋之强袭炸裂」并展示加入手卡。
function c85497611.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查效果处理时自己怪兽区域是否仍有空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向控制者发送选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让控制者从自己卡组·墓地选择1只满足 spfilter（且受王家长眠之谷过滤）的「异色眼」怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c85497611.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 将所选「异色眼」怪兽以表侧表示特殊召唤到自己场上，并确认特殊召唤成功。
		if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0
			-- 检查自己卡组是否存在可加入手卡的「螺旋之强袭炸裂」。
			and Duel.IsExistingMatchingCard(c85497611.thfilter,tp,LOCATION_DECK,0,1,nil)
			-- 询问控制者是否要从卡组把「螺旋之强袭炸裂」加入手卡。
			and Duel.SelectYesNo(tp,aux.Stringid(85497611,2)) then  --"是否把「螺旋之强袭炸裂」加入手卡？"
			-- 中断当前效果处理，使后续检索与前面的特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 向控制者发送选择要加入手卡的卡的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 让控制者从自己卡组选择1张满足 thfilter 条件的「螺旋之强袭炸裂」。
			local tg=Duel.SelectMatchingCard(tp,c85497611.thfilter,tp,LOCATION_DECK,0,1,1,nil)
			-- 将所选的「螺旋之强袭炸裂」加入手卡。
			Duel.SendtoHand(tg,nil,REASON_EFFECT)
			-- 向对方玩家确认加入手卡的「螺旋之强袭炸裂」。
			Duel.ConfirmCards(1-tp,tg)
		end
	end
end
