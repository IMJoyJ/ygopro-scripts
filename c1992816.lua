--No.9 天蓋星ダイソン・スフィア
-- 效果：
-- 9星怪兽×2
-- ①：持有比这张卡高的攻击力的怪兽在对方场上存在的场合，自己主要阶段1把这张卡1个超量素材取除才能发动。这个回合，这张卡可以直接攻击。
-- ②：持有超量素材的这张卡被攻击的战斗步骤才能发动1次。那次攻击无效。
-- ③：这张卡没有超量素材的状态被选择作为攻击对象时，以自己墓地2只怪兽为对象才能发动。那些怪兽在这张卡下面重叠作为超量素材。
function c1992816.initial_effect(c)
	-- 定义超量召唤手续：9星怪兽×2
	aux.AddXyzProcedure(c,nil,9,2)
	c:EnableReviveLimit()
	-- 效果②：持有超量素材的这张卡被攻击的战斗步骤才能发动1次。那次攻击无效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1992816,0))  --"攻击无效"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMING_BATTLE_PHASE)
	e1:SetCondition(c1992816.atkcon)
	e1:SetCost(c1992816.atkcost)
	e1:SetOperation(c1992816.atkop)
	c:RegisterEffect(e1)
	-- 效果③：这张卡没有超量素材的状态被选择作为攻击对象时，以自己墓地2只怪兽为对象才能发动。那些怪兽在这张卡下面重叠作为超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1992816,1))  --"增加素材"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c1992816.olcon)
	e2:SetTarget(c1992816.oltg)
	e2:SetOperation(c1992816.olop)
	c:RegisterEffect(e2)
	-- 效果①：持有比这张卡高的攻击力的怪兽在对方场上存在的场合，自己主要阶段1把这张卡1个超量素材取除才能发动。这个回合，这张卡可以直接攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(1992816,2))  --"直接攻击"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c1992816.dacon)
	e3:SetCost(c1992816.dacost)
	e3:SetOperation(c1992816.daop)
	-- 【真缺陷/YGO400】效果①是仅赋予自身本回合直接攻击能力的纯战阶临时效果。按OCG裁定，在先攻第1回合或无法进入战斗阶段（EFFECT_CANNOT_BP，如受灵魂交错等影响）的回合不能发动此类效果。但dacon仅检查了Duel.GetCurrentPhase()==PHASE_MAIN1，未校验Duel.IsAbleToEnterBP()（或直接改用aux.bpcon），导致先攻第1回合或战阶被跳过时仍可误发动并取除超量素材。
	c:RegisterEffect(e3)
end
-- 在辅助表中登记本卡的「No.」编号为9
aux.xyz_number[1992816]=9
-- ②效果发动条件：自身必须是当前攻击对象且持有至少1个超量素材（EVENT_FREE_CHAIN且无伤害步骤标志，因此仅能在战斗步骤发动）
function c1992816.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前被攻击怪兽是否为自身，且自身超量素材数不为0
	return e:GetHandler()==Duel.GetAttackTarget() and e:GetHandler():GetOverlayCount()~=0
end
-- ②效果次数限制（写在Cost中）：检查自身是否尚未登记本卡标记，发动时注册直至伤害步骤结束重置的标记，实现每次被攻击的战斗步骤各能发动1次（符合官方FAQ fid=12452）
function c1992816.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(1992816)==0 end
	e:GetHandler():RegisterFlagEffect(1992816,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE,0,1)
end
-- 执行②效果处理：无效当前的攻击
function c1992816.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用引擎接口无效此次攻击
	Duel.NegateAttack()
end
-- ③效果发动条件：自身没有超量素材且为超量怪兽
function c1992816.olcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayCount()==0 and e:GetHandler():IsType(TYPE_XYZ)
end
-- 素材过滤器：属于怪兽卡且可作为超量素材叠放
function c1992816.matfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanOverlay()
end
-- ③效果Target处理：检查并选取我方墓地2只可作为超量素材的怪兽作为对象，登记涉及墓地的操作信息
function c1992816.oltg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c1992816.matfilter(chkc) end
	-- 检查我方墓地是否存在至少2只可成为对象且可叠放的怪兽
	if chk==0 then return Duel.IsExistingTarget(c1992816.matfilter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向我方提示选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 从我方墓地精准选取2只合格怪兽作为本连锁对象
	local g=Duel.SelectTarget(tp,c1992816.matfilter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 登记本次连锁涉及移动2张墓地卡片的操作信息（供王家长眠之谷等判定）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,2,0,0)
end
-- 处理时过滤器：目标怪兽仍与本效果关联且可作为超量素材叠放
function c1992816.olfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsCanOverlay()
end
-- 执行③效果处理：若自身仍与效果关联，将仍然有效的对象怪兽全部重叠到自身下面作为超量素材
function c1992816.olop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 读取对象卡片组并筛选出仍与效果关联且可叠放的怪兽
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c1992816.olfilter,nil,e)
		if g:GetCount()>0 then
			-- 将筛选后的怪兽叠放到自身下面作为超量素材
			Duel.Overlay(c,g)
		end
	end
end
-- 过滤器：表侧表示且攻击力严格高于参数atk（自身攻击力）的怪兽
function c1992816.dafilter(c,atk)
	return c:IsFaceup() and c:GetAttack()>atk
end
-- ①效果发动条件：判断处于主要阶段1且对方场上存在攻击力高于自身的表侧表示怪兽。【缺陷】缺少Duel.IsAbleToEnterBP()校验（见第37行YGO400诊断）。
function c1992816.dacon(e,tp,eg,ep,ev,re,r,rp)
	-- 仅检查当前阶段是否为主要阶段1；【缺陷/YGO400】未同时校验是否允许进入战斗阶段（先攻第1回合或受EFFECT_CANNOT_BP影响时不应允许发动），建议补充Duel.IsAbleToEnterBP()或改用aux.bpcon。
	return Duel.GetCurrentPhase()==PHASE_MAIN1
		-- 检查对方怪兽区域是否存在攻击力高于自身当前攻击力的表侧表示怪兽
		and Duel.IsExistingMatchingCard(c1992816.dafilter,tp,0,LOCATION_MZONE,1,nil,e:GetHandler():GetAttack())
end
-- ①效果Cost处理：检查并取除自身1个超量素材作为发动代价
function c1992816.dacost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 执行①效果处理：若自身仍表侧表示且与效果关联，重新确认对方场上存在攻击力高于自身的表侧表示怪兽，然后赋予自身本回合直接攻击能力
function c1992816.daop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e)
		-- 效果处理时再次确认对方场上存在攻击力高于自身当前攻击力的表侧表示怪兽
		and Duel.IsExistingMatchingCard(c1992816.dafilter,tp,0,LOCATION_MZONE,1,nil,c:GetAttack()) then
		-- 这个回合，这张卡可以直接攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
