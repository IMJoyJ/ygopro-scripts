--稲妻の戦士－ギルフォード・ザ・ライトニング
local s,id,o=GetID()
-- 初始化卡片效果：注册解放3只怪兽特殊召唤手续e1、连锁限制效果e2、特召送墓效果e3以及送墓检索效果e4。
function s.initial_effect(c)
	-- 这张卡可以把自己场上3只怪兽解放从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 以包含原本持有者是对方的怪兽在内解放把这张卡特殊召唤的场合，直到连锁结束时对方不能把效果发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetOperation(s.limop)
	c:RegisterEffect(e2)
	-- ①：用这张卡的方法特殊召唤的场合发动。对方必须把对方场上的怪兽全部送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(s.tgcon)
	e3:SetTarget(s.tgtg)
	e3:SetOperation(s.tgop)
	c:RegisterEffect(e3)
	-- ②：这个卡名的②效果1回合只能使用1次。这张卡被送去墓地的场合才能发动。这个回合的结束阶段，从卡组把1只战士族怪兽加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCountLimit(1,id)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
end
-- 解放素材组合校验函数：检查必选的额外解放卡数量是否满足要求，并确认解放后己方主怪兽区有空位。
function s.relcheck(g,tp,mustg)
	local m=mustg:GetCount()
	if m>0 then
		local hit=(g&mustg):GetCount()
		if m>=3 then
			if hit<3 then return false end
		elseif hit~=m then
			return false
		end
	end
	-- 检查解放卡片组g后己方主怪兽区是否仍有空位，且这些怪兽确实可为特殊召唤解放。
	return aux.mzctcheckrel(g,tp,REASON_SPSUMMON)
end
-- 特殊召唤条件函数：判断场上是否存在满足3只解放组合要求的可解放怪兽。
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取玩家tp当前可为特殊召唤而解放的怪兽卡片组。
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON)
	local mustg=rg:Filter(Card.IsHasEffect,nil,EFFECT_EXTRA_RELEASE)
	return rg:CheckSubGroup(s.relcheck,3,3,tp,mustg)
end
-- 特殊召唤目标选择函数：提示玩家选择3只满足条件的解放怪兽并保存至LabelObject。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取玩家tp当前可为特殊召唤而解放的怪兽卡片组。
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON)
	local mustg=rg:Filter(Card.IsHasEffect,nil,EFFECT_EXTRA_RELEASE)
	-- 向玩家tp发送选择要解放的卡片的界面提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local sg=rg:SelectSubGroup(tp,s.relcheck,true,3,3,tp,mustg)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 过滤函数：判断卡片的原本持有者是否为对方（1-tp）。
function s.cfilter(c,tp)
	return c:GetOwner()==1-tp
end
-- 特殊召唤处理函数：解放选中的3只怪兽，并根据是否包含对方原本持有的怪兽登记不同标签值的标识。
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤手续的原因解放卡片组g。
	Duel.Release(g,REASON_SPSUMMON)
	if g:IsExists(s.cfilter,1,nil,tp) then
		c:RegisterFlagEffect(id,RESET_EVENT+0xff0000,0,1,1)
	else
		c:RegisterFlagEffect(id,RESET_EVENT+0xff0000,0,1,0)
	end
	g:DeleteGroup()
end
-- 连锁限制处理函数：若特召标识标签值为1，则设置直到连锁结束时限制对方连锁。
function s.limop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFlagEffectLabel(id)==1 then
		-- 设置直到当前连锁结束时生效的连锁限制函数s.chlimit。
		Duel.SetChainLimitTillChainEnd(s.chlimit)
	end
end
-- 连锁限制回调函数：仅允许己方玩家（tp==rp）进行连锁，禁止对方发动效果。
function s.chlimit(e,rp,tp)
	return tp==rp
end
-- 效果e3发动条件函数：检测此卡是否带有通过自身手续特召成功时登记的标识。
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)>0
end
-- 效果e3目标设置函数：获取对方场上所有怪兽并登记送去墓地的操作信息。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区域中的所有卡片组g。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if chk==0 then return true end
	if g:GetCount()>0 then
		-- 向引擎登记将对方怪兽区全部卡片送去墓地的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,g:GetCount(),1-tp,LOCATION_MZONE)
	end
end
-- 效果e3处理函数：若对方场上存在怪兽，令其因规则原因全部送去墓地。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区域中的所有卡片组g。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if g:GetCount()>0 then
		-- 以规则原因（REASON_RULE）由对方将怪兽卡片组g全部送去墓地。
		Duel.SendtoGrave(g,REASON_RULE,1-tp)
	end
end
-- 效果e4处理函数：注册一个持续至本回合结束阶段的场地诱发辅助效果以执行延迟检索。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合的结束阶段，从卡组把1只战士族怪兽加入手卡。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetCondition(s.thcon2)
	e1:SetOperation(s.thop2)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册在结束阶段触发检索的场地辅助效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- 检索目标过滤函数：筛选卡组中可加入手卡的战士族怪兽。
function s.thfilter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsAbleToHand()
end
-- 结束阶段检索触发条件函数：检查己方卡组中是否存在可加入手卡的战士族怪兽。
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检测己方卡组中是否至少存在1张满足s.thfilter条件的卡。
	return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
end
-- 结束阶段检索处理函数：播放卡片提示动画，让玩家从卡组选1只战士族怪兽加入手卡并展示。
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	-- 播放本卡（id）的卡片发动提示动画。
	Duel.Hint(HINT_CARD,0,id)
	-- 向玩家tp发送选择要加入手卡的卡片的界面提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己卡组选择1张满足s.thfilter条件的战士族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的怪兽加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开展示加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
