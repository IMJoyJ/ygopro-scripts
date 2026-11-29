--Angelechy Castellan
local s,id,o=GetID()
-- 注册同调召唤手续以及这张卡的除外、当作永续魔法放置时堆墓与限制同连锁多次发动等效果
function s.initial_effect(c)
	-- 设置同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：1回合1次，以从这张卡来看处于邻接纵列的对方怪兽区域的1只怪兽，或者处于隔1列纵列的对方魔法与陷阱区域的1张卡为对象才能发动。那张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	-- 辅助效果：当这张卡移动至魔法与陷阱区域成为永续魔法卡时，记录标记或立即触发自定义事件以响应②效果。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_MOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetOperation(s.flagop)
	c:RegisterEffect(e2)
	-- 辅助效果：在连锁处理结束时检测移动标记，为当作永续魔法卡放置的这张卡触发②效果的自定义事件。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetRange(LOCATION_SZONE)
	e3:SetOperation(s.raiseop)
	c:RegisterEffect(e3)
	-- ②：这张卡当作永续魔法卡在魔法与陷阱区域表侧表示放置的场合才能发动。从卡组把1张「具象天使」卡送去墓地。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_TOGRAVE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_CUSTOM+id)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,id+o)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(s.tgcon)
	e4:SetTarget(s.tgtg)
	e4:SetOperation(s.tgop)
	c:RegisterEffect(e4)
	-- ③：只要这张卡当作永续魔法卡存在，双方玩家在同一连锁中不能在自己已经发动过效果后再次把卡的效果发动。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_CANNOT_ACTIVATE)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetRange(LOCATION_SZONE)
	e5:SetTargetRange(1,1)
	e5:SetCondition(s.tgcon)
	e5:SetValue(s.actlimit)
	c:RegisterEffect(e5)
end
-- 过滤函数：检查对方场上的卡是否可除外，且处于与这张卡相邻纵列的怪兽区或相隔1列的魔陷区（不含场地区）
function s.rmfilter(c,ec)
	-- 获取对方卡片c在怪兽区列坐标系下的位置序号（0~4）
	local seq1=aux.MZoneSequence(c:GetSequence())
	-- 获取这张卡ec在怪兽区列坐标系下的位置序号（0~4）
	local seq2=aux.MZoneSequence(ec:GetSequence())
	return c:IsAbleToRemove()
		and (c:IsLocation(LOCATION_MZONE) and math.abs(4-seq1-seq2)==1
		or c:IsLocation(LOCATION_SZONE) and math.abs(4-seq1-seq2)==2 and c:GetSequence()~=5)
end
-- ①效果的目标检查与取对象函数：选择对方场上符合列位置条件的1张卡为对象并记录除外操作信息
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(1-tp) and s.rmfilter(chkc,c) and chkc~=c end
	-- 检查对方场上是否存在可作为对象的符合列位置条件的卡
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_ONFIELD,1,c,c) end
	-- 向玩家tp发送选择要除外卡片的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从对方场上选择1张符合条件的卡作为效果对象
	local g=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,1,c,c)
	-- 设置本次效果操作信息为除外所选对象卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ①效果的处理函数：若对象卡仍与连锁有联系且在场上，则将其表侧表示除外
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选取的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 将对象卡以效果表侧表示除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
-- 辅助效果处理：当自身以永续魔法形式处于魔陷区时，若处于连锁中则打上标记，否则直接触发自定义事件
function s.flagop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) or c:GetType()~=TYPE_SPELL+TYPE_CONTINUOUS then return end
	-- 判断当前是否处于连锁处理过程中
	if Duel.GetCurrentChain()>0 then
		c:RegisterFlagEffect(id+o,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1)
	else
		-- 为这张卡触发自定义单体事件 EVENT_CUSTOM+id
		Duel.RaiseSingleEvent(c,EVENT_CUSTOM+id,e,0,tp,tp,0)
	end
end
-- 连锁处理结束时的辅助处理：若自身为永续魔法且带有移动标记，则触发自定义事件
function s.raiseop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetType()~=TYPE_SPELL+TYPE_CONTINUOUS then return end
	if c:GetFlagEffect(id+o)~=0 then
		-- 为这张卡触发自定义单体事件 EVENT_CUSTOM+id
		Duel.RaiseSingleEvent(c,EVENT_CUSTOM+id,e,0,tp,tp,0)
	end
end
-- ②③效果的条件检查：确认这张卡当前卡片类型为永续魔法
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetType()==TYPE_SPELL+TYPE_CONTINUOUS
end
-- 过滤函数：筛选可送去墓地的「具象天使」(0x1e2)卡
function s.tgfilter(c)
	return c:IsSetCard(0x1e2) and c:IsAbleToGrave()
end
-- ②效果的目标检查：确认卡组存在「具象天使」卡并设置送去墓地操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可送去墓地的「具象天使」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置本次效果操作信息为从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组选择1张「具象天使」卡送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择要送去墓地卡片的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp从自己卡组选择1张「具象天使」卡
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选择的卡以效果送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ③效果的发动限制判定：检查当前连锁中玩家tp是否已经发动过效果，若是则禁止其再次发动
function s.actlimit(e,te,tp)
	-- 获取当前连锁的总环数
	local ct=Duel.GetCurrentChain()
	for i=1,ct do
		-- 检查第i环连锁的发动玩家是否为当前欲发动效果的玩家tp
		if Duel.GetChainInfo(i,CHAININFO_TRIGGERING_PLAYER)==tp then
			return true
		end
	end
	return false
end
