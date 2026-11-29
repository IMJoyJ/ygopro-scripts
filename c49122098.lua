--マジックカード「エネミーコントローラー」
local s,id,o=GetID()
-- 初始化卡片效果，登记自身卡名记述并注册共用1回合1次限制的①②效果
function s.initial_effect(c)
	-- 登记此卡效果文本中记述了自身卡名(id)
	aux.AddCodeList(c,id)
	-- ①：支付1000基本分，以对方场上1只表侧表示怪兽为对象才能发动。从以下效果选择1个适用：那只怪兽破坏，或把那只怪兽作为上级召唤所需的解放从手卡把1只怪兽通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从卡组把1张同名卡加入手卡（与①效果共用1回合1次的发动限制）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	-- 设置②效果的发动代价为将墓地的这张卡表侧表示除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果代价支付：检查并支付1000基本分
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否有至少1000基本分可供支付
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让玩家支付1000基本分
	Duel.PayLPCost(tp,1000)
end
-- 过滤函数：筛选表侧表示的卡
function s.filter(c)
	return c:IsFaceup()
end
-- ①效果目标检查与取对象：以对方场上1只表侧表示怪兽为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.filter(chkc) end
	-- 检查对方怪兽区是否存在表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 发送提示信息，让玩家选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择对方怪兽区1只表侧表示怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置破坏操作信息（标记可能破坏该对象怪兽）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 辅助函数：临时为目标怪兽赋予「可作为上级召唤的必须代替解放」效果
function s.regeffect(c,ec)
	-- 选择破坏对象怪兽，或以对象怪兽作为代替解放从手卡通常召唤1只怪兽。
	local e=Effect.CreateEffect(ec)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_EXTRA_RELEASE)
	e:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e,true)
	return e
end
-- 过滤函数：判断手卡中的怪兽能否使用1只额外解放进行通常召唤或里侧盖放
function s.sumfilter(c)
	local res=c:IsSummonable(true,nil,1) or c:IsMSetable(true,nil,1)
	return res
end
-- ①效果处理：让玩家选择破坏对象怪兽，或利用对象怪兽作为代替解放从手卡召唤或盖放1只怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取取对象的第一张卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		local b1=true
		local tse=s.regeffect(tc,e:GetHandler())
		-- 临时赋予tc代替解放效果后，检查手卡是否存在可借此上级召唤的怪兽
		local b2=Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil,e)
		tse:Reset()
		-- 弹出选项让玩家选择适用破坏还是代替解放上级召唤
		local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1},
			{b2,aux.Stringid(id,3),2})
		if op==1 then
			-- 选项1处理：破坏对象怪兽tc
			Duel.Destroy(tc,REASON_EFFECT)
		else
			-- 发送提示信息，让玩家选择要召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
			tse=s.regeffect(tc,e:GetHandler())
			-- 临时赋予tc代替解放效果后，从手卡选择1只可上级召唤或盖放的怪兽
			local g=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil,e)
			tse:Reset()
			local sc=g:GetFirst()
			if sc then
				local se=s.regeffect(tc,e:GetHandler())
				local restored=false
				local cleanups={}
				local function restore()
					if restored then return end
					restored=true
					se:Reset()
					for _,ce in ipairs(cleanups) do
						ce:Reset()
					end
				end
				local function reg_restore(event,con)
					-- 在上级召唤解放发生后自动移除临时代替解放效果，并执行所选怪兽的表侧通常召唤或里侧守备盖放；以及②效果从卡组检索同名卡加入手卡。
					local rse=Effect.CreateEffect(e:GetHandler())
					rse:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
					rse:SetCode(event)
					if con then
						rse:SetCondition(con)
					end
					rse:SetOperation(restore)
					-- 注册用于清理临时代替解放效果的场地持续效果rse
					Duel.RegisterEffect(rse,tp)
					table.insert(cleanups,rse)
				end
				reg_restore(EVENT_RELEASE,function(e2,tp,eg,ep,ev,re,r,rp)
					return r&REASON_SUMMON~=0
				end)
				local s1=sc:IsSummonable(true,nil,1)
				local s2=sc:IsMSetable(true,nil,1)
				-- 若所选怪兽既可表侧召唤又可里侧盖放，则由玩家选择表示形式，否则按唯一可用方式执行
				if (s1 and s2 and Duel.SelectPosition(tp,sc,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)==POS_FACEUP_ATTACK) or not s2 then
					-- 执行所选怪兽的表侧攻击表示通常召唤
					Duel.Summon(tp,sc,true,nil,1)
				elseif s2 then
					-- 执行所选怪兽的里侧守备表示通常召唤（盖放）
					Duel.MSet(tp,sc,true,nil,1)
				else
					se:Reset()
				end
			end
		end
	end
end
-- 过滤函数：筛选卡组中可加入手卡的同名卡(id)
function s.thfilter(c)
	return c:IsCode(id) and c:IsAbleToHand()
end
-- ②效果目标检查：确认卡组中存在同名卡并设置检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否有至少1张同名卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：从卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：从卡组选1张同名卡加入手卡并向对方展示
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示信息，让玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张同名卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选卡片加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
