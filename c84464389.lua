--ヴァレルロード・FF・ドラゴン
-- 效果：
-- 暗属性连接怪兽＋暗属性怪兽
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡融合召唤的场合才能发动。从卡组把1只「弹丸」怪兽加入手卡。
-- ②：以自己场上1只暗属性怪兽为对象才能发动。自己的墓地·除外状态的1只暗属性连接怪兽当作攻击力上升500的装备魔法卡使用给作为对象的怪兽装备。
-- ③：这张卡作为连接素材送去墓地的场合，以场上1张卡为对象才能发动。那张卡破坏。
local s,id,o=GetID()
-- 初始化卡片效果：添加苏生限制与融合召唤手续，注册融合召唤检索的①效果、从墓地/除外装备暗属性连接怪兽的②效果以及作连接素材送墓破坏的③效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加融合召唤手续：素材1为暗属性连接怪兽，素材2为暗属性怪兽，允许简易融合（insf=true）
	aux.AddFusionProcFun2(c,s.mfilter,aux.FilterBoolFunction(Card.IsFusionAttribute,ATTRIBUTE_DARK),true)
	-- 这个卡名的①②③的效果1回合各能使用1次。①：这张卡融合召唤的场合才能发动。从卡组把1只「弹丸」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索效果"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1只暗属性怪兽为对象才能发动。自己的墓地·除外状态的1只暗属性连接怪兽当作攻击力上升500的装备魔法卡使用给作为对象的怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"装备效果"
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
	-- ③：这张卡作为连接素材送去墓地的场合，以场上1张卡为对象才能发动。那张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"破坏效果"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 融合素材1过滤：必须是暗属性连接怪兽
function s.mfilter(c)
	return c:IsFusionType(TYPE_LINK) and c:IsFusionAttribute(ATTRIBUTE_DARK)
end
-- 效果①的发动条件：这张卡是以融合召唤方式特殊召唤成功的
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 检索目标过滤：卡名含有「弹丸」的怪兽卡且能够加入手卡
function s.thfilter(c)
	return c:IsSetCard(0x102) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果①的发动校验：检查卡组是否存在可加入手卡的「弹丸」怪兽并登记检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：自己卡组存在至少1只满足thfilter的「弹丸」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果①的效果处理：从卡组选择1只「弹丸」怪兽加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组选择1只满足thfilter的「弹丸」怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选怪兽以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示确认所加入手卡的「弹丸」怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果②的场上目标过滤：表侧表示的暗属性怪兽，且自己的墓地或除外区域存在可作为装备卡的暗属性连接怪兽
function s.eqfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsFaceup()
		-- 检查自己墓地·除外区域是否存在至少1只满足eqfilter2的可装备暗属性连接怪兽
		and Duel.IsExistingMatchingCard(s.eqfilter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,tp)
end
-- 效果②的装备卡过滤：表侧（含墓地）暗属性连接怪兽、未受禁止令影响且满足魔陷区唯一性校验
function s.eqfilter2(c,tp)
	return c:IsFaceupEx() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_LINK) and not c:IsForbidden()
		and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- 效果②的发动校验与取对象处理：校验魔陷区空位及己方怪兽区存在暗属性怪兽，选择1只并登记离开墓地操作信息
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验 if chkc then 缺少单侧控制者限定 chkc:IsControler(tp)，与下方 Duel.IsExistingTarget/Duel.SelectTarget 只限自己怪兽区不一致。若受暗迁士等转移对象效果影响，可能将对象错误转移至对方场上的暗属性怪兽，违背卡文「以自己场上1只暗属性怪兽为对象」。应补上 and chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc,tp) end
	-- 发动前提检查：自己魔陷区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在至少1只满足eqfilter且可成为效果对象的暗属性怪兽
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向自己玩家发送提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己从己方怪兽区域选择1只满足eqfilter的暗属性怪兽并设为效果对象
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置当前连锁的操作信息：可能涉及卡离开墓地（用于王家长眠之谷等检测；注：第6参数写为0而非LOCATION_GRAVE，但效果处理阶段仍通过NecroValleyFilter保护）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 效果②的效果处理：从墓地·除外区选择1只暗属性连接怪兽装备给仍与连锁关联的目标暗属性怪兽，并赋予装备限制与攻击力上升500效果
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔陷区域是否仍有空位，没有则终止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	-- 获取当前连锁指定的暗属性怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) and tc:IsFaceup() then
		-- 向自己玩家发送提示：请选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让自己从墓地或除外区选择1只符合eqfilter2且不受王家长眠之谷影响的暗属性连接怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter2),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,tp)
		local ec=g:GetFirst()
		-- 执行装备：若未选到卡或装备失败则终止处理
		if not ec or not Duel.Equip(tp,ec,tc) then return end
		-- 当作……装备魔法卡使用给作为对象的怪兽装备。（赋予仅限装备给目标怪兽tc的装备限制效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		e1:SetLabelObject(tc)
		ec:RegisterEffect(e1)
		-- 当作攻击力上升500的装备魔法卡使用
		local e2=Effect.CreateEffect(ec)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(500)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e2)
	end
end
-- 装备限制函数：仅允许装备给LabelObject所记录的目标暗属性怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 效果③的发动条件：作为连接素材（r==REASON_LINK）且当前位于墓地
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return r==REASON_LINK and e:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- 效果③的发动校验与取对象处理：检查双方场上存在可破坏的卡，选择1张并登记破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 发动前提检查：自己或对方场上存在至少1张可成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从自己或对方场上选择1张卡并设为效果对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：预计破坏所选的1张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果③的效果处理：获取目标卡，若仍与当前连锁保持联系且在场上则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的破坏对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 以效果原因破坏目标卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
