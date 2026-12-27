--リターン・オブ・ザ・ワールド
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：作为这张卡的发动时的效果处理，从卡组把1只仪式怪兽除外。
-- ②：可以把这张卡送去墓地，从以下效果选择1个发动。
-- ●直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上1只怪兽解放或者作为解放的代替而让自己墓地1只仪式怪兽回到卡组，把这张卡的①的效果除外的怪兽仪式召唤。
-- ●这张卡的效果除外的怪兽加入手卡。
function c81306186.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：作为这张卡的发动时的效果处理，从卡组把1只仪式怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,81306186)
	e1:SetTarget(c81306186.rmtg)
	e1:SetOperation(c81306186.rmop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：可以把这张卡送去墓地，从以下效果选择1个发动。●直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上1只怪兽解放或者作为解放的代替而让自己墓地1只仪式怪兽回到卡组，把这张卡的①的效果除外的怪兽仪式召唤。●这张卡的效果除外的怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,81306186)
	e2:SetLabelObject(e1)
	e2:SetCost(c81306186.cost)
	e2:SetTarget(c81306186.target)
	c:RegisterEffect(e2)
end
-- 定义①效果的检索过滤函数：检查卡片是否同时为怪兽与仪式类型（0x81即TYPE_MONSTER+TYPE_RITUAL）且可被除外。
function c81306186.filter(c)
	return bit.band(c:GetType(),0x81)==0x81 and c:IsAbleToRemove()
end
-- 定义①效果的对象/操作信息函数：检查卡组是否存在可除外的仪式怪兽并登记除外操作信息。
function c81306186.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验：自己卡组至少存在1只满足条件的仪式怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c81306186.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从自己卡组除外1张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数：从卡组选择1只仪式怪兽表侧除外，成功除外后为其打上标记并保存在e1的LabelObject中供②效果追踪。
function c81306186.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己卡组选择1只仪式怪兽并取出该卡对象。
	local tc=Duel.SelectMatchingCard(tp,c81306186.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	-- 将所选仪式怪兽表侧除外，若成功除外则继续打标记并记录关联。
	if tc and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 then
		tc:RegisterFlagEffect(81306186,RESET_EVENT+RESETS_STANDARD,0,0)
		e:SetLabelObject(tc)
	end
end
-- 定义②效果的发动代价函数：检查这张卡能否作为代价送去墓地并执行送墓。
function c81306186.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将魔法与陷阱区域的这张卡作为代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 定义②效果的对象/选择与操作信息函数：校验①效果除外的怪兽仍处于表侧且带标记，判定仪式召唤（b1）与回收手卡（b2）两分支可用性，让玩家选择其一并动态设置效果分类、处理函数及操作信息。
function c81306186.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetLabelObject():GetLabelObject()
	-- 获取自己主要怪兽区的可用空位数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chk==0 then
		if not tc or tc:IsFacedown() or tc:GetFlagEffect(81306186)==0 then return false end
		local b1=tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
			-- 发动前校验（仪式召唤分支）：检查手卡、场上或墓地是否存在至少1只符合等级与解放/回卡组条件的素材怪兽。
			and Duel.IsExistingMatchingCard(c81306186.relfilter,tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_GRAVE,0,1,tc,e,tp,tc,ft)
		local b2=tc:IsAbleToHand()
		return b1 or b2
	end
	local b1=tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
		-- 发动时选项判定（仪式召唤分支）：再次检查手卡、场上或墓地是否存在符合条件的仪式素材怪兽。
		and Duel.IsExistingMatchingCard(c81306186.relfilter,tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_GRAVE,0,1,tc,e,tp,tc,ft)
	local b2=tc:IsAbleToHand()
	local sel=0
	if b1 and b2 then
		-- 当两个选项均满足时，让玩家在「除外的怪兽仪式召唤」与「除外的怪兽加入手卡」中选择1个。
		sel=Duel.SelectOption(tp,aux.Stringid(81306186,0),aux.Stringid(81306186,1))  --"除外的怪兽仪式召唤/除外的怪兽加入手卡"
	elseif b1 then
		-- 当仅满足仪式召唤分支时，展示并确认选择「除外的怪兽仪式召唤」。
		sel=Duel.SelectOption(tp,aux.Stringid(81306186,0))  --"除外的怪兽仪式召唤"
	else
		-- 当仅满足回收手卡分支时，展示并确认选择「除外的怪兽加入手卡」（序号加1对齐为sel==1）。
		sel=Duel.SelectOption(tp,aux.Stringid(81306186,1))+1  --"除外的怪兽加入手卡"
	end
	if sel==0 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e:SetOperation(c81306186.spop)
		-- 登记将①效果除外的仪式怪兽tc特殊召唤的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
		-- 登记可能从自己墓地将卡返回卡组的操作信息（注：第70行SetCategory漏加了CATEGORY_TODECK，属轻微遗漏）。
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
	else
		e:SetCategory(CATEGORY_TOHAND)
		e:SetOperation(c81306186.thop)
		-- 登记将①效果除外的仪式怪兽tc加入手卡的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,tc,1,0,0)
	end
end
-- 定义②效果的仪式素材过滤函数：校验素材等级不低于目标仪式怪兽、满足对方可能存在的mat_filter限制；墓地素材需为仪式怪兽、有空位且可回卡组；手卡·场上素材需校验格子与可被效果解放。
function c81306186.relfilter(c,e,tp,tc,ft)
	if not c:IsLevelAbove(tc:GetLevel()) then return false end
	if tc.mat_filter and not tc.mat_filter(c,tp) then return false end
	if c:IsLocation(LOCATION_GRAVE) then
		return c:IsType(TYPE_RITUAL) and ft>0 and c:IsAbleToDeck()
	else
		-- 【真实缺陷/LUA105及并发逻辑bug】存在两处真实缺陷：(1)LUA105：c:IsReleasableByEffect(e)多余传入1个参数e，ocgcore/libcard.cpp(2579-2589)的card_is_releasable_by_effect执行check_param_count(L,1)仅接受self并直接忽略多余参数，改从core.reason_effect读取（此处因effect.cpp调用前已设为e而侥幸生效，但写法错误且误导，应改为c:IsReleasableByEffect()）；(2)严重逻辑漏洞：ft>0 or c:IsControler(tp)在主要怪兽区已满(ft==0)时，因field.cpp(126)对LOCATION_HAND手卡同样设置current.controler=tp，手卡怪兽（以及额外怪兽区怪兽）也会满足IsControler(tp)，导致空位为0时仍误许解放手卡或额外怪兽区怪兽并使随后的特殊召唤失败。应改用Duel.GetMZoneCount(tp,c)>0。
		return (ft>0 or c:IsControler(tp)) and c:IsReleasableByEffect(e)
	end
end
-- 定义②效果仪式召唤分支的处理函数：确认除外怪兽状态仍有效且可被仪式召唤后，从手卡·场上·墓地选择1只符合条件的素材执行回卡组或解放，随后将该怪兽完成仪式召唤与苏生限制解除。
function c81306186.spop(e,tp,eg,ep,ev,re,r,rp)
	local rc=e:GetLabelObject():GetLabelObject()
	if not rc or rc:IsFacedown() or rc:GetFlagEffect(81306186)==0 then return end
	if not rc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) then return end
	-- 处理时重新获取自己主要怪兽区的可用空位数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 向自己发送选择提示：请选择要解放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 从自己手卡·场上·墓地选择1只不受王家长眠之谷影响且满足条件的仪式素材怪兽。
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c81306186.relfilter),tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_GRAVE,0,1,1,rc,e,tp,rc,ft):GetFirst()
	if tc then
		rc:SetMaterial(Group.FromCards(tc))
		if tc:IsLocation(LOCATION_GRAVE) then
			-- 对选定的墓地仪式怪兽播放被选中提示动画。
			Duel.HintSelection(Group.FromCards(tc))
			-- 以效果·仪式素材原因将所选墓地仪式怪兽洗回卡组，若未能成功回卡组则中止后续召唤。
			if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)==0 then return end
		else
			-- 以效果·仪式素材原因解放所选手卡或场上的怪兽，若未能成功解放则中止后续召唤。
			if Duel.Release(tc,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)==0 then return end
		end
		-- 以仪式召唤方式将①效果除外的怪兽表侧特殊召唤到自己场上。
		Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		rc:CompleteProcedure()
	end
end
-- 定义②效果加入手卡分支的处理函数：确认除外怪兽仍表侧且带标记后将其加入手卡。
function c81306186.thop(e,tp,eg,ep,ev,re,r,rp)
	local rc=e:GetLabelObject():GetLabelObject()
	if not rc or rc:IsFacedown() or rc:GetFlagEffect(81306186)==0 then return end
	-- 将①效果除外的仪式怪兽以效果原因加入持有者手卡。
	Duel.SendtoHand(rc,nil,REASON_EFFECT)
end
