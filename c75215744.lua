--弩級軍貫－いくら型一番艦
-- 效果：
-- 4星怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡超量召唤成功的场合才能发动。那些作为超量召唤的素材的怪兽的以下效果适用。
-- ●「舍利军贯」：自己从卡组抽1张。
-- ●「鲑鱼子军贯」：这张卡在同1次的战斗阶段中可以作2次攻击。
-- ②：1回合1次，从额外卡组特殊召唤的自己的「军贯」怪兽给与对方战斗伤害时，以对方场上1张卡为对象才能发动。那张卡破坏。
function c75215744.initial_effect(c)
	-- 记录此卡效果文本中记载了「舍利军贯」（24639891）与「鲑鱼子军贯」（61027400）的卡名。
	aux.AddCodeList(c,24639891,61027400)
	-- 注册超量召唤手续：需要2只4星怪兽作为超量素材。
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- 在超量召唤时检查素材中是否包含「舍利军贯」和「鲑鱼子军贯」，并将对应标记位写入①效果的Label。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(c75215744.valcheck)
	c:RegisterEffect(e0)
	-- ①：这张卡超量召唤成功的场合才能发动。那些作为超量召唤的素材的怪兽的以下效果适用。●「舍利军贯」：自己从卡组抽1张。●「鲑鱼子军贯」：这张卡在同1次的战斗阶段中可以作2次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75215744,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,75215744)
	e1:SetCondition(c75215744.effcon)
	e1:SetTarget(c75215744.efftg)
	e1:SetOperation(c75215744.effop)
	c:RegisterEffect(e1)
	e0:SetLabelObject(e1)
	-- ②：1回合1次，从额外卡组特殊召唤的自己的「军贯」怪兽给与对方战斗伤害时，以对方场上1张卡为对象才能发动。那张卡破坏。[真实缺陷/YGO402] 第30行e2:SetCategory(CATEGORY_TOHAND)误写为回手卡分类（疑似复制粘贴笔误），实际destg与desop均为破坏效果，应改为CATEGORY_DESTROY。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(75215744,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c75215744.descon)
	e2:SetTarget(c75215744.destg)
	e2:SetOperation(c75215744.desop)
	c:RegisterEffect(e2)
end
-- 素材检查函数：检测素材中是否含有24639891（「舍利军贯」，标记位1）和61027400（「鲑鱼子军贯」，标记位2），将位掩码存到关联效果e1的Label中。
function c75215744.valcheck(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local flag=0
	if c:GetMaterial():FilterCount(Card.IsCode,nil,24639891)>0 then flag=flag|1 end
	if c:GetMaterial():FilterCount(Card.IsCode,nil,61027400)>0 then flag=flag|2 end
	e:GetLabelObject():SetLabel(flag)
end
-- ①效果的发动条件函数：确认这张卡是以超量召唤方式特殊召唤的。
function c75215744.effcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①效果的发动检测函数：读取素材标记chk1/chk2，判断是否可发动，并根据是否含「舍利军贯」素材动态设置CATEGORY_DRAW及操作信息。
function c75215744.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local chk1=e:GetLabel()&1>0
	local chk2=e:GetLabel()&2>0
	-- 发动合法性检查：若以「舍利军贯」为素材则需能抽1张，或只要以「鲑鱼子军贯」为素材即可发动。
	if chk==0 then return (chk1 and Duel.IsPlayerCanDraw(tp,1) or chk2) end
	if chk1 then
		e:SetCategory(CATEGORY_DRAW)
		-- 设置操作信息：预计由发动方从卡组抽1张卡。
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	else
		e:SetCategory(0)
	end
end
-- ①效果的处理函数：若以「舍利军贯」为素材则抽1张；若以「鲑鱼子军贯」为素材则在中断效果后赋予自身同1次战斗阶段可作2次攻击的效果。
function c75215744.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local chk1=e:GetLabel()&1>0
	local chk2=e:GetLabel()&2>0
	if chk1 then
		-- 发动方从卡组抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	if chk2 then
		-- 中断当前效果处理，使抽卡与赋予额外攻击次数视为不同时处理。
		Duel.BreakEffect()
		-- ●「鲑鱼子军贯」：这张卡在同1次的战斗阶段中可以作2次攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：确认造成战斗伤害的是自己场上从额外卡组特殊召唤的「军贯」怪兽且受伤害方是对方。
function c75215744.descon(e,tp,eg,ep,ev,re,r,rp)
	local rc=eg:GetFirst()
	return ep~=tp and rc:IsControler(tp) and rc:IsSetCard(0x166) and rc:IsSummonLocation(LOCATION_EXTRA)
end
-- ②效果的发动检测与取对象函数：校验对象转移合法性，检查对方场上是否有可取对象的卡，让发动方选择1张作为对象并设置破坏操作信息。
function c75215744.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
	-- 发动合法性检查：确认对方场上至少存在1张可成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向发动方显示提示信息“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动方从对方场上选择1张卡作为本次连锁的对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：预计破坏选中的对象卡g（1张）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数：获取对象卡，若仍与效果关联则将其破坏。
function c75215744.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果破坏对象卡tc。[真实缺陷/YGO402] 该行所属发动型效果e2的SetCategory误写为CATEGORY_TOHAND而非CATEGORY_DESTROY，与destg的SetOperationInfo及实际Duel.Destroy不符，会导致依赖e:GetCategory()判定破坏效果的卡牌（如星尘龙/代破等）和AI误判。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
