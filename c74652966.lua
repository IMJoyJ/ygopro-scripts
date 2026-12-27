--コード・オブ・ソウル
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己场上有连接怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己主要阶段才能发动。这个回合，自己要把「转生炎兽」连接怪兽连接召唤的场合1次，可以只用自己场上1只同名「转生炎兽」连接怪兽为素材作连接召唤。
-- ③：对方主要阶段，把墓地的这张卡除外才能发动。进行1只连接3以上的电子界族连接怪兽的连接召唤。
function c74652966.initial_effect(c)
	-- ①：自己场上有连接怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(74652966,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,74652966)
	e1:SetCondition(c74652966.spcon)
	e1:SetTarget(c74652966.sptg)
	e1:SetOperation(c74652966.spop)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段才能发动。这个回合，自己要把「转生炎兽」连接怪兽连接召唤的场合1次，可以只用自己场上1只同名「转生炎兽」连接怪兽为素材作连接召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(74652966,1))  --"赋予转生连接"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	-- 【静态诊断YGO327真实缺陷】e2:SetCountLimit(1,44201739+1)使用了与本卡(74652966)无关的卡号44201739，疑似复制粘贴遗漏修改HOPT卡号，会导致本卡②效果与卡号44201739相关效果错误共享回合次数限制且未绑定到本卡卡号，应改为74652966+1
	e2:SetCountLimit(1,44201739+1)
	e2:SetOperation(c74652966.efop)
	c:RegisterEffect(e2)
	-- ③：对方主要阶段，把墓地的这张卡除外才能发动。进行1只连接3以上的电子界族连接怪兽的连接召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(74652966,2))  --"加速连接"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(0,TIMING_MAIN_END)
	-- 【静态诊断YGO327真实缺陷】e3:SetCountLimit(1,44201739+2)使用了与本卡(74652966)无关的卡号44201739，疑似复制粘贴遗漏修改HOPT卡号，会导致本卡③效果与卡号44201739相关效果错误共享回合次数限制且未绑定到本卡卡号，应改为74652966+2（另注：第28行e3误设了EFFECT_FLAG_CARD_TARGET，但lktg/lkop实际不取对象）
	e3:SetCountLimit(1,44201739+2)
	e3:SetCondition(c74652966.lkcon)
	-- ③效果代价函数：将墓地的这张卡除外作为发动代价（aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c74652966.lktg)
	e3:SetOperation(c74652966.lkop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选场上表侧表示的连接怪兽
function c74652966.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
-- ①效果发动条件：自己场上有表侧表示的连接怪兽存在
function c74652966.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧表示的连接怪兽
	return Duel.IsExistingMatchingCard(c74652966.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的对象/信息函数：检查自己怪兽区有空位且这张卡可以特殊召唤，并设置特殊召唤操作信息
function c74652966.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次连锁特殊召唤这张卡的操作信息（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若这张卡仍与效果有联系，则以表侧表示特殊召唤到自己场上
function c74652966.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ②效果处理函数：构造一个仅允许用1只同名「转生炎兽」连接怪兽为素材的连接召唤手续效果e1，并通过EFFECT_TYPE_GRANT直到回合结束赋予额外卡组中的「转生炎兽」连接怪兽
function c74652966.efop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，自己要把「转生炎兽」连接怪兽连接召唤的场合1次，可以只用自己场上1只同名「转生炎兽」连接怪兽为素材作连接召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(74652966,3))  --"用「炽魂代码人」的效果连接召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_EXTRA)
	-- 【静态诊断YGO327真实缺陷】e1:SetCountLimit(1,44201739+200)使用了与本卡(74652966)无关的卡号44201739，疑似复制粘贴遗漏修改HOPT卡号，会导致转生连接1次的使用限制与卡号44201739相关效果错误共享，应改为74652966+200
	e1:SetCountLimit(1,44201739+200)
	e1:SetCondition(c74652966.linkcon)
	e1:SetOperation(c74652966.linkop)
	e1:SetValue(SUMMON_TYPE_LINK)
	-- 通过EFFECT_TYPE_GRANT将上述特殊连接召唤手续赋予自己额外卡组的「转生炎兽」连接怪兽直到回合结束，并实现对应的素材过滤、召唤条件与加速连接相关函数。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e2:SetTargetRange(LOCATION_EXTRA,0)
	e2:SetTarget(c74652966.mattg)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetLabelObject(e1)
	-- 将赋予特殊连接召唤手续的场地效果e2注册给玩家tp
	Duel.RegisterEffect(e2,tp)
end
-- 过滤函数：筛选可作为lc连接素材、卡名与lc相同且本身为连接怪兽的自己场上表侧怪兽，同时校验额外卡组格子与必须作为连接素材等限制
function c74652966.lmfilter(c,lc,tp,og,lmat)
	return c:IsFaceup() and c:IsCanBeLinkMaterial(lc) and c:IsLinkCode(lc:GetCode()) and c:IsLinkType(TYPE_LINK)
		-- 检查以c为素材离场后从额外卡组特召lc的可用格子是否大于0，并检查c是否满足EFFECT_MUST_BE_LMATERIAL规则限制
		and Duel.GetLocationCountFromEx(tp,tp,c,lc)>0 and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_LMATERIAL)
		and (not og or og:IsContains(c)) and (not lmat or lmat==c)
end
-- 特殊连接召唤手续的条件函数：检查自己场上是否存在符合lmfilter的1只同名「转生炎兽」连接怪兽
function c74652966.linkcon(e,c,og,lmat,min,max)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否存在至少1只满足lmfilter条件的连接素材怪兽
	return Duel.IsExistingMatchingCard(c74652966.lmfilter,tp,LOCATION_MZONE,0,1,nil,c,tp,og,lmat)
end
-- 特殊连接召唤手续的操作函数：从自己场上选择1只同名「转生炎兽」连接怪兽作为连接素材送去墓地
function c74652966.linkop(e,tp,eg,ep,ev,re,r,rp,c,og,lmat,min,max)
	-- 让玩家从自己怪兽区选择1只满足lmfilter条件的怪兽作为连接素材
	local mg=Duel.SelectMatchingCard(tp,c74652966.lmfilter,tp,LOCATION_MZONE,0,1,1,nil,c,tp,og,lmat)
	c:SetMaterial(mg)
	-- 将选中的连接素材怪兽以REASON_MATERIAL+REASON_LINK送去墓地
	Duel.SendtoGrave(mg,REASON_MATERIAL+REASON_LINK)
end
-- Grant目标函数：筛选属于「转生炎兽」（0x119）字段的连接怪兽
function c74652966.mattg(e,c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_LINK)
end
-- ③效果发动条件：当前为对方回合的主要阶段1或主要阶段2
function c74652966.lkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为对方，且当前阶段为主要阶段1或主要阶段2
	return Duel.GetTurnPlayer()==1-tp and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
-- 过滤函数：筛选当前可以进行连接召唤的连接3以上的电子界族连接怪兽
function c74652966.lkfilter(c)
	return c:IsLinkSummonable(nil) and c:IsRace(RACE_CYBERSE) and c:IsLinkAbove(3)
end
-- ③效果的对象/信息函数：检查额外卡组是否存在满足lkfilter的怪兽并设置特殊召唤操作信息
function c74652966.lktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只可连接召唤的连接3以上电子界族连接怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c74652966.lkfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置本次连锁进行1次特殊召唤的操作信息（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ③效果处理函数：从额外卡组选择1只可连接召唤的连接3以上电子界族连接怪兽并进行连接召唤
function c74652966.lkop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己玩家选择要连接召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足lkfilter条件的连接怪兽
	local g=Duel.SelectMatchingCard(tp,c74652966.lkfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 以选中的怪兽进行连接召唤（使用默认素材选择）
		Duel.LinkSummon(tp,tc,nil)
	end
end
