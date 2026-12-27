--超電導戦士 リニア・マグナム±
-- 效果：
-- 这张卡不能通常召唤。「超电导战士 线性磁炮王±」1回合1次在从自己的手卡·卡组·场上（表侧表示）把2只原本等级是4星以下的「磁石战士」怪兽送去墓地的场合可以特殊召唤。这个卡名的①②的效果1回合各能使用1次。
-- ①：以场上1只其他的地属性怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那个攻击力一半数值。
-- ②：这张卡被破坏送去墓地的场合发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：先启用苏生限制（不能通常召唤），再依次注册特殊召唤手续 e1、攻击力上升起动效果 e2 和被破坏回收诱发效果 e3。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。「超电导战士 线性磁炮王±」1回合1次在从自己的手卡·卡组·场上（表侧表示）把2只原本等级是4星以下的「磁石战士」怪兽送去墓地的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ①：以场上1只其他的地属性怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那个攻击力一半数值。（这个卡名的①的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"攻击力上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- ②：这张卡被破坏送去墓地的场合发动。这张卡加入手卡。（这个卡名的②的效果1回合只能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"回到手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 定义特殊召唤手续的素材过滤函数：检查卡片在手卡/卡组或场上表侧表示、属于「磁石战士」(0x2066)字段、原本等级小于5且可作为代价送去墓地。
function s.tgfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x2066) and c:GetOriginalLevel()<5 and c:IsAbleToGraveAsCost()
end
-- 定义特殊召唤手续的成立条件函数：收集手卡·卡组·怪兽区的候选怪兽，检查是否存在2只送墓后自己场上仍有空位的组合。
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区域、手卡与卡组中所有满足 tgfilter 条件的候选「磁石战士」怪兽组。
	local mg=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_DECK,0,nil)
	-- 检查候选怪兽组中是否存在恰选2只且送墓后自己怪兽区域仍有可用空位的子集。
	return mg:CheckSubGroup(aux.mzctcheck,2,2,tp)
end
-- 定义特殊召唤手续的目标选择函数：让玩家选择2只符合条件且送墓后留有怪兽区空位的怪兽并暂存至 LabelObject。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区域、手卡与卡组中所有满足 tgfilter 条件的候选怪兽组。
	local mg=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_MZONE+LOCATION_HAND+LOCATION_DECK,0,nil)
	-- 向玩家发出提示信息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从候选怪兽组中选择2只（允许取消）且满足送墓后有空位的子集。
	local sg=mg:SelectSubGroup(tp,aux.mzctcheck,true,2,2,tp)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 定义特殊召唤手续的处理函数：将暂存的2只怪兽以特殊召唤手续原因送去墓地并释放卡片组引用。
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以 REASON_SPSUMMON 原因将所选的2只「磁石战士」怪兽送去墓地。
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 定义①效果的对象过滤函数：检查怪兽是否表侧表示、攻击力大于0且为地属性。
function s.atkfilter(c)
	-- 检查卡片是否攻击力不为0的表侧表示怪兽且属性为地属性。
	return aux.nzatk(c) and c:IsAttribute(ATTRIBUTE_EARTH)
end
-- 定义①效果的对象选择与合法性检查函数：校验转移对象，检查并选择场上1只除自身外的地属性且有攻击力的怪兽。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷-YGO304] 对象转移校验 `if chkc then` 缺少 `chkc~=e:GetHandler()` 自身排除条件。由于卡文①明确要求选择「场上1只其他的地属性怪兽」，而下方 IsExistingTarget/SelectTarget 均排除了 e:GetHandler()，且 s.atkfilter 未排除自身（本卡本身也是地属性且有攻击力），若被暗迁士等效果转移对象至本卡自身，该校验会错误返回 true，违反「其他的」限制。应在条件中补充 `and chkc~=e:GetHandler()`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.atkfilter(chkc) end
	-- 发动前检查双方场上是否存在至少1只除本卡自身外满足 atkfilter 条件的地属性怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向玩家发出提示信息：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方场上选择1只除本卡自身外满足条件的地属性怪兽并设为当前连锁的效果对象。
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- 定义①效果的处理函数：若双方卡片仍为表侧表示且与连锁相关联，则使自身攻击力直到回合结束时上升对象攻击力一半（向上取整）的数值。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的第一个效果对象卡片。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain()
		and c:IsFaceup() and c:IsRelateToChain() then
		-- 这张卡的攻击力直到回合结束时上升那个攻击力一半数值。（向上取整计算增益，重置条件包含标准离场/里侧/无效及回合结束阶段）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(math.ceil(tc:GetAttack()/2))
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- 定义②效果的发动条件函数：检查这张卡送去墓地的原因是否为破坏（战斗破坏或效果破坏）。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY)
end
-- 定义②效果的对象/发动检查函数：检查这张卡是否可以加入手卡并设置加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置当前连锁的操作信息：分类为加入手卡，目标为这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 定义②效果的处理函数：若这张卡仍与连锁相关联且不受王家长眠之谷效果限制，则将其加入手卡并向对方展示确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查此卡仍与当前连锁相关联，且能够不受王家长眠之谷等墓地封锁效果阻碍地移动。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 以效果原因将这张卡从墓地加入持有者手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的这张卡进行确认。
		Duel.ConfirmCards(1-tp,c)
	end
end
