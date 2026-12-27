--フライアのリンゴ
-- 效果：
-- ①：以最多有自己场上的「女武神」怪兽数量的对方墓地的卡为对象才能发动。那些卡除外。
-- ②：盖放的这张卡因对方的效果从场上离开，被送去墓地的场合或者被除外的场合才能发动。自己从卡组抽出自己场上的「女武神」怪兽的数量＋1张。
function c43341600.initial_effect(c)
	-- ①：以最多有自己场上的「女武神」怪兽数量的对方墓地的卡为对象才能发动。那些卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c43341600.target)
	e1:SetOperation(c43341600.activate)
	c:RegisterEffect(e1)
	-- ②：盖放的这张卡因对方的效果从场上离开，被送去墓地的场合或者被除外的场合才能发动。自己从卡组抽出自己场上的「女武神」怪兽的数量＋1张。（注：e3通过Clone复用于EVENT_REMOVE，且drcon中rp~=tp存在YGO104不严谨写法）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCondition(c43341600.drcon)
	e2:SetTarget(c43341600.drtg)
	e2:SetOperation(c43341600.drop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e3)
end
-- 定义「女武神」怪兽过滤函数：表侧表示且字段包含「女武神」（0x122）
function c43341600.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x122)
end
-- 定义①效果的取对象检查与选择逻辑：要求自己怪兽区有「女武神」怪兽且对方墓地有可被取为对象并除外的卡
function c43341600.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsAbleToRemove() and chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) end
	-- 发动条件检查：确认自己怪兽区是否存在至少1只表侧表示的「女武神」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c43341600.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 发动条件检查：确认对方墓地是否存在至少1张可被取为对象并除外的卡
		and Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 统计自己怪兽区表侧表示的「女武神」怪兽数量，作为最多可选择的对象数上限
	local ct=Duel.GetMatchingGroupCount(c43341600.cfilter,tp,LOCATION_MZONE,0,nil)
	-- 发送提示信息，引导玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家选择对方墓地1至ct张可除外的卡作为连锁对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,ct,nil)
	-- 设置操作信息：告知引擎将要从对方墓地除外g中的卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),1-tp,LOCATION_GRAVE)
end
-- 定义①效果的处理函数：筛选仍与本效果保持关联的对象卡并将其除外
function c43341600.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象卡片组并过滤出仍与当前效果有关联的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		-- 将关联的对象卡以表侧表示按效果原因除外
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
-- 定义②效果的发动条件：盖放状态从场上因对方效果离开（注：第47行rp~=tp存在YGO104警告）
function c43341600.drcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【潜在缺陷 / YGO104】判定对方效果原因玩家使用了rp~=tp而非rp==1-tp。据ocgcore(processor.cpp:3120)，当发生REASON_EFFECT|REASON_REPLACE等特殊破坏路径时reason_player可为PLAYER_NONE，此时rp~=tp会错误成立（与卡文「因对方的效果」不符）。虽一般效果操作rp为0或1，但仍应严格改为rp==1-tp
	return c:IsReason(REASON_EFFECT) and rp~=tp and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEDOWN)
end
-- 定义②效果的目标设定：计算当前自己场上「女武神」怪兽数并检查能否抽卡ct+1张
function c43341600.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己怪兽区表侧表示的「女武神」怪兽数量
	local ct=Duel.GetMatchingGroupCount(c43341600.cfilter,tp,LOCATION_MZONE,0,nil)
	-- 发动条件检查：确认自己当前是否可以效果抽ct+1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,ct+1) end
	-- 将当前连锁的对象玩家设置为发动者tp
	Duel.SetTargetPlayer(tp)
	-- 设置操作信息：告知引擎tp预计将抽ct+1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct+1)
end
-- 定义②效果的处理函数：效果处理时重新统计场上「女武神」怪兽数并抽卡
function c43341600.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象玩家p
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 效果处理时重新计算p场上表侧表示的「女武神」怪兽数量
	local ct=Duel.GetMatchingGroupCount(c43341600.cfilter,p,LOCATION_MZONE,0,nil)
	-- 让玩家p从卡组以效果原因抽出ct+1张卡
	Duel.Draw(p,ct+1,REASON_EFFECT)
end
