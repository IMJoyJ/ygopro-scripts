--メガリス・ベトール
-- 效果：
-- 「巨石遗物」卡降临。这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡从手卡丢弃才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放，从手卡把1只「巨石遗物」仪式怪兽仪式召唤。
-- ②：这张卡仪式召唤成功的场合，以最多有自己墓地的仪式怪兽种类数量的对方场上的卡为对象才能发动。那些卡破坏。
function c99628747.initial_effect(c)
	c:EnableReviveLimit()
	-- 基于通用仪式召唤模板创建①效果对象（暂不注册，pause=true），限定目标怪兽满足 c99628747.filter（「巨石遗物」且排除自身）、素材满足 c99628747.matfilter（排除自身），等级合计须大于等于目标等级，后续再改写为手卡起动效果并绑定丢弃代价。
	local e1=aux.AddRitualProcGreater2(c,c99628747.filter,nil,nil,c99628747.matfilter,true)
	e1:SetDescription(aux.Stringid(99628747,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCode(0)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,99628747)
	e1:SetCost(c99628747.rscost)
	c:RegisterEffect(e1)
	-- ②：这张卡仪式召唤成功的场合，以最多有自己墓地的仪式怪兽种类数量的对方场上的卡为对象才能发动。那些卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(99628747,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,99628748)
	e2:SetCondition(c99628747.descon)
	e2:SetTarget(c99628747.destg)
	e2:SetOperation(c99628747.desop)
	c:RegisterEffect(e2)
end
-- 仪式怪兽过滤器：筛选卡名含有「巨石遗物」（0x138）的怪兽，在检测或选择阶段（chk 为真）排除这张卡自身（因为①效果发动时代价已将其丢弃）。
function c99628747.filter(c,e,tp,chk)
	return c:IsSetCard(0x138) and (not chk or c~=e:GetHandler())
end
-- 仪式素材过滤器：在检测或选择阶段（chk 为真）排除这张卡自身，避免将作为发动代价丢弃的本卡误算为可用解放素材。
function c99628747.matfilter(c,e,tp,chk)
	return not chk or c~=e:GetHandler()
end
-- ①效果的发动代价函数：检测时确认这张卡可以从手卡丢弃，支付代价时将这张卡作为代价丢弃送去墓地。
function c99628747.rscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 将这张卡以代价和丢弃原因（REASON_COST+REASON_DISCARD）从手卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 墓地计数过滤器：筛选同时属于仪式（TYPE_RITUAL）和怪兽（TYPE_MONSTER）类型的卡，用于统计自己墓地的仪式怪兽种类数量。
function c99628747.cfilter(c)
	return c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER)
end
-- ②效果的发动条件函数：判断这张卡是否通过仪式召唤（SUMMON_TYPE_RITUAL）特殊召唤成功。
function c99628747.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- ②效果的对象重验证与发动检测函数：处理取对象重新验证（须在场上且由对方控制）以及发动前条件检查（注意第47行漏用 Duel.IsExistingTarget）。
function c99628747.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动前检查：确认自己墓地至少存在1只仪式怪兽（从而至少可选择1个破坏对象）。
	if chk==0 then return Duel.IsExistingMatchingCard(c99628747.cfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 【真实缺陷/YGO304】发动前检查对方场上是否有卡，但错误使用了 Duel.IsExistingMatchingCard(aux.TRUE,...) 而非 Duel.IsExistingTarget。因本效果是取对象效果（EFFECT_FLAG_CARD_TARGET）且实际选择时调用 Duel.SelectTarget，缺少 IsCanBeEffectTarget 校验会导致对方场上所有卡均不能成为效果对象时仍允许发动，随后无合法对象可选；应改为 Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil)。
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取自己墓地中所有仪式怪兽组成卡片组 g，供后续按卡名去重统计种类数量。
	local g=Duel.GetMatchingGroup(c99628747.cfilter,tp,LOCATION_GRAVE,0,nil)
	local gc=g:GetClassCount(Card.GetCode)
	-- 向发动方玩家发送选择提示：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动方从对方场上选择1张至多 gc 张（自己墓地不同卡名的仪式怪兽种类数）卡作为破坏对象，并自动建立取对象关联。
	local sg=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,gc,nil)
	-- 设置当前连锁的操作信息：包含破坏分类（CATEGORY_DESTROY），目标为所选卡片组 sg，数量为 sg:GetCount()。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ②效果的处理函数：筛选出结算时仍与本效果保持关联的对象卡，若数量大于0则将其全部破坏。
function c99628747.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的所有对象卡，并过滤保留结算时仍与本效果相关联的卡。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 将仍与本效果关联的目标卡以效果原因（REASON_EFFECT）破坏。
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
