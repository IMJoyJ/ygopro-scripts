--光帰への契り
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只「塞尼特」怪兽加入手卡。
-- ②：这张卡在墓地存在的状态，自己把「塞尼特」仪式怪兽从手卡丢弃的场合，把这张卡除外才能发动。把持有丢弃的怪兽的攻击力以下的攻击力的1只效果怪兽以外的融合怪兽从额外卡组当作通常怪兽卡使用特殊召唤。这个回合，这个效果特殊召唤的怪兽不能直接攻击，自己不能把不死族以外的怪兽的效果发动。
local s,id,o=GetID()
-- 注册卡片初始效果：①魔法发动检索「塞尼特」怪兽；②墓地延迟监听丢弃事件，除外自身从额外特召融合怪兽
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把1只「塞尼特」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 为自身注册合并延迟事件监听（监听 EVENT_DISCARD），防止同一连锁中多次丢弃导致多次触发，返回自定义事件码 custom_code
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_DISCARD)
	-- ②：这张卡在墓地存在的状态，自己把「塞尼特」仪式怪兽从手卡丢弃的场合，把这张卡除外才能发动。把持有丢弃的怪兽的攻击力以下的攻击力的1只效果怪兽以外的融合怪兽从额外卡组当作通常怪兽卡使用特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(custom_code)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	-- ②效果发动代价：使用 aux.bfgcost 检查并表侧除外墓地的这张卡
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果检索过滤函数：卡名含有「塞尼特」（0x1eb）、属于怪兽卡且可加入手卡
function s.thfilter(c)
	return c:IsSetCard(0x1eb) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果发动前检查与操作信息设置：确认卡组存在可检索的「塞尼特」怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查己方卡组中是否存在至少1张满足 thfilter 的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置回手操作信息：预计从己方卡组加入1张卡到手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从己方卡组选1只「塞尼特」怪兽加入手卡并向对方展示确认
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方从卡组选择1只满足 thfilter 的「塞尼特」怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的怪兽加入其持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡片以确认满足检索条件
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果事件过滤函数：判断卡片是否是己方（前控制者为 tp）的「塞尼特」（0x1eb）仪式怪兽
function s.cfilter(c,tp)
	return c:IsSetCard(0x1eb) and c:IsType(TYPE_RITUAL) and c:IsPreviousControler(tp)
end
-- ②效果发动条件：被丢弃的卡片组 eg 中存在至少1只己方的「塞尼特」仪式怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- ②效果特召过滤函数：非效果怪兽的融合怪兽，能从额外怪兽区通常特召出场，且丢弃的仪式怪兽中存在攻击力不低于其原本攻击力（GetTextAttack）的怪兽
function s.spfilter(c,e,tp,sg)
	return c:IsType(TYPE_FUSION) and not c:IsType(TYPE_EFFECT)
		-- 检查目标怪兽能否以效果特召至己方场上且从额外卡组特殊召唤有可用格子
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and sg:IsExists(Card.IsAttackAbove,1,nil,c:GetTextAttack())
end
-- ②效果发动前检查与信息记录：缓存满足条件的被丢弃「塞尼特」仪式怪兽组 sg，检查额外卡组是否存在合法目标并设置特召操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local sg=eg:Filter(s.cfilter,nil,tp)
	-- 发动前检查己方额外卡组是否存在满足 spfilter 的非效果融合怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,sg) end
	sg:KeepAlive()
	e:SetLabelObject(sg)
	-- 设置特殊召唤操作信息：预计从己方额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理：释放缓存组并从额外卡组选1只符合条件的融合怪兽进行分步特殊召唤，赋予其当作通常怪兽使用及本回合不能直接攻击效果，最后施加不死族以外怪兽效果发动自肃
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sg=e:GetLabelObject()
	-- 发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从额外卡组选择1只满足 spfilter 的融合怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,sg)
	sg:DeleteGroup()
	local tc=g:GetFirst()
	-- 【脚本真缺陷(LUA109)】ocgcore 的 Duel.SpecialSummonStep 返回布尔值（true/false），Lua 中 false~=0 恒为真，导致即便特召失败也会错误进入分支给 tc 注册通常怪兽与不能直接攻击效果；应去掉 ~=0 直接判断 Duel.SpecialSummonStep(...)
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 当作通常怪兽卡使用
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,2))  --"当作通常怪兽卡使用"
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ADD_CARD_TYPE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CLIENT_HINT)
		e1:SetValue(TYPE_NORMAL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1,true)
		-- 这个回合，这个效果特殊召唤的怪兽不能直接攻击，
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2,true)
	end
	-- 结束分步特殊召唤过程，正式完成特殊召唤并触发相应时点
	Duel.SpecialSummonComplete()
	-- 自己不能把不死族以外的怪兽的效果发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetTargetRange(1,0)
	e2:SetValue(s.actlimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 在玩家场上注册持续至回合结束的效果发动限制，禁止自己发动不死族以外的怪兽效果
	Duel.RegisterEffect(e2,tp)
end
-- 自肃过滤函数：若发动的效果属于怪兽效果且其处理卡片种族不是不死族，则返回 true（禁止发动）
function s.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not rc:IsRace(RACE_ZOMBIE)
end
