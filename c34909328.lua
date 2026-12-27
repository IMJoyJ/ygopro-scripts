--ライゼオル・デッドネーダー
-- 效果：
-- 4星「雷火沸动」怪兽×2只以上
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。把自己墓地1只怪兽作为这张卡的超量素材。
-- ②：对方把卡的效果发动时，把这张卡1个超量素材取除，以场上1张卡为对象才能发动。那张卡破坏。
-- ③：自己场上的超量怪兽被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
local s,id,o=GetID()
-- 初始化卡片效果：注册超量召唤手续、苏生限制以及①②③三个效果
function s.initial_effect(c)
	-- 定义超量召唤手续：使用 2 只以上 4 星「雷火沸动」（0x1be）怪兽（上限 99 只）叠放召唤
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x1be),4,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合才能发动。把自己墓地1只怪兽作为这张卡的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"获取素材"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.mttg)
	e1:SetOperation(s.mtop)
	c:RegisterEffect(e1)
	-- ②：对方把卡的效果发动时，把这张卡1个超量素材取除，以场上1张卡为对象才能发动。那张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏效果"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.descon)
	e2:SetCost(s.descost)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ③：自己场上的超量怪兽被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.desreptg)
	e3:SetValue(s.desrepval)
	e3:SetOperation(s.desrepop)
	c:RegisterEffect(e3)
end
-- ①效果的墓地怪兽过滤函数：筛选可作为超量素材且不受本效果免疫的怪兽
function s.mtfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanOverlay() and not (e and c:IsImmuneToEffect(e))
end
-- ①效果的发动检查与操作信息设置：确认自身仍为超量怪兽且墓地有可叠放的怪兽
function s.mttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ)
		-- 检查自己墓地是否存在至少 1 只符合条件的怪兽
		and Duel.IsExistingMatchingCard(s.mtfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置操作信息：预期离开墓地 1 张卡。【真实缺陷/YGO384】第 6 参数 target_param 误写为 0 而非 LOCATION_GRAVE；由于王家长眠之谷（c47355498）检测 CATEGORY_LEAVE_GRAVE 时严格校验第 6 参数 == LOCATION_GRAVE，此行写法属于无效死代码（不过 mtop 内已使用 aux.NecroValleyFilter 保护，实际处理时王谷仍能拦住）。正确写法应为 Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,0,0)
end
-- ①效果的处理函数：若自身仍与效果相关，则从自己墓地选择 1 只怪兽（受王谷过滤）作为超量素材
function s.mtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 提示玩家 tp 选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让玩家 tp 从自己墓地选择 1 只不受王谷限制且可作为超量素材的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.mtfilter),tp,LOCATION_GRAVE,0,1,1,nil,e)
	if g:GetCount()>0 then
		-- 将选中的墓地怪兽组 g 叠放为这张卡 c 的超量素材
		Duel.Overlay(c,g)
	end
end
-- ②效果的发动条件：检查触发连锁的发动者 rp 是否为对方
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- ②效果的发动代价：检查并取除这张卡 1 个超量素材
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动检查与取对象操作：确认场上存在可破坏的对象卡，选择 1 张并记录破坏信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 检查双方场上是否存在至少 1 张可成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家 tp 选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家 tp 从双方场上选择 1 张卡作为效果对象
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：预计破坏选中的对象卡 g（1 张）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数：若对象卡仍与效果相关，则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果指定的对象卡 tc
	local tc=Duel.GetFirstTarget()
	-- 若对象卡 tc 仍与效果相关，则以效果原因将其破坏
	if tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
-- ③效果的代破目标过滤函数：筛选自己场上表侧表示、因战斗或效果将被破坏且并非由代替破坏原因引发的超量怪兽
function s.repfilter(c,tp)
	return c:IsControler(tp) and c:IsType(TYPE_XYZ) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ③效果的代替破坏检查：确认待破坏事件组 eg 中有符合条件的超量怪兽，且这张卡有 1 个超量素材可按效果原因取除
function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return eg:IsExists(s.repfilter,1,nil,tp)
		and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
	-- 询问玩家 tp 是否适用这张卡的代替破坏效果（提示文本 96）
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- ③效果的代替破坏判定函数：返回待检查卡片 c 是否属于本效果保护范围
function s.desrepval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
-- ③效果的代替破坏处理函数：取除这张卡 1 个超量素材并提示发动了该卡的效果
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	-- 向双方显示发动提示动画，标明适用了「雷火沸动死旋爆震机」的代破效果
	Duel.Hint(HINT_CARD,0,id)
end
