--CNo.39 希望皇ホープレイ・ヴィクトリー
-- 效果：
-- 5星怪兽×3
-- ①：这张卡攻击的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
-- ②：这张卡有「希望皇 霍普」怪兽在作为超量素材的场合，得到以下效果。
-- ●这张卡向对方的表侧表示怪兽攻击宣言时，把这张卡1个超量素材取除才能发动。直到回合结束时，那只对方怪兽的效果无效化，这张卡的攻击力上升那只对方怪兽的攻击力数值。
function c87911394.initial_effect(c)
	-- 定义超量召唤手续：使用3只5星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,5,3)
	c:EnableReviveLimit()
	-- 对应效果①：这张卡攻击的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。（注：actcon仅判断攻击者为自身，在ygopro中覆盖从攻击宣言到伤害步骤结束的整个战斗过程）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetValue(c87911394.aclimit)
	e1:SetCondition(c87911394.actcon)
	c:RegisterEffect(e1)
	-- 对应效果②：这张卡有「希望皇 霍普」怪兽在作为超量素材的场合，得到以下效果。●这张卡向对方的表侧表示怪兽攻击宣言时，把这张卡1个超量素材取除才能发动。直到回合结束时，那只对方怪兽的效果无效化，这张卡的攻击力上升那只对方怪兽的攻击力数值。（官方补充说明为不取对象的诱发效果）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(87911394,0))  --"效果无效化"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCondition(c87911394.atkcon)
	e2:SetCost(c87911394.atkcost)
	e2:SetTarget(c87911394.atktg)
	e2:SetOperation(c87911394.atkop)
	c:RegisterEffect(e2)
end
-- 在辅助表中登记该「No.」超量怪兽的编号为39（供与编号相关的卡效果检测）
aux.xyz_number[87911394]=39
-- 限制过滤：禁止对方进行属于魔法·陷阱卡发动（EFFECT_TYPE_ACTIVATE）的操作
function c87911394.aclimit(e,re,tp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- 永续效果①的适用条件：检查当前攻击的怪兽是否为这张卡
function c87911394.actcon(e)
	-- 判断当前攻击怪兽（Duel.GetAttacker()）是否等于本效果的持有者自身
	return Duel.GetAttacker()==e:GetHandler()
end
-- 效果②●的发动条件：检查存在表侧表示的攻击对象怪兽，且这张卡的超量素材组中存在至少1只卡名含「希望皇 霍普」（0x107f）的怪兽
function c87911394.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中的攻击对象怪兽at
	local at=Duel.GetAttackTarget()
	return at and at:IsFaceup() and e:GetHandler():GetOverlayGroup():IsExists(Card.IsSetCard,1,nil,0x107f)
end
-- 效果②●的发动代价：确认这张卡可取除1个超量素材，并以REASON_COST取除1个超量素材
function c87911394.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 效果②●的发动登记：不取对象，通过SetTargetCard记录当前攻击对象以便效果处理时校验关联性
function c87911394.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前攻击对象怪兽记入本次连锁的关联卡（广义target，不构成取对象）
	Duel.SetTargetCard(Duel.GetAttackTarget())
end
-- 效果②●的处理：若攻击对象仍表侧存在且与效果有关联，先将其效果无效化并立即刷新状态，再读取其当前攻击力并给自身注册上升该数值的单一效果（【真实缺陷 / YGO401】第69行错误设置EFFECT_FLAG_CANNOT_DISABLE且第71行缺少+RESET_DISABLE，详见第71行注释）
function c87911394.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时登记的攻击对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 对应效果②●：直到回合结束时，那只对方怪兽的效果无效化（针对怪兽本身的效果无效，EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对应效果②●：直到回合结束时，那只对方怪兽的效果无效化（针对已发动效果的无效，EFFECT_DISABLE_EFFECT）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 立即刷新tc的无效状态，确保紧接着的tc:GetAttack()读取的是其效果被无效后的当前攻击力（参见官方FAQ fid=12838，如对方为特拉戈迪亚则先变为0再加攻）
		Duel.AdjustInstantly(tc)
		local atk=tc:GetAttack()
		if c:IsFaceup() and c:IsRelateToEffect(e) then
			-- 对应效果②●：这张卡的攻击力上升那只对方怪兽的攻击力数值。（【真实缺陷 / YGO401】第69行错误设置EFFECT_FLAG_CANNOT_DISABLE且第71行缺少+RESET_DISABLE，详见第71行注释）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(atk)
			-- 【真实缺陷 / YGO401】第69行设置了EFFECT_FLAG_CANNOT_DISABLE且本行SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)缺少+RESET_DISABLE。原因：本效果虽同时无效对方怪兽效果，但攻守变化部分仅可能作用于自身，结构上与官方OCG FAQ 18191中作为核心例证的《水晶翼同调龙》①完全同构（该FAQ明确定性：自身にのみ適用可能な攻守增减在怪兽效果被《无限泡影》《效果遮蒙者》等无效时应失效且不再恢复；本卡官方Q&A虽未单独列出被无效专项问答，按现行FAQ 18191通则仍属仅适用自身攻守变更）。影响：在ocgcore中，EFFECT_FLAG_CANNOT_DISABLE导致本卡在加攻后受到《技能抽取》《无限泡影》《效果遮蒙者》等无效期间攻击力上升依然不消失，缺少RESET_DISABLE也导致临时无效结束后无法永久重置。正确思路：移除第69行EFFECT_FLAG_CANNOT_DISABLE，并将本行改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)（对tc施加的e1/e2无效效果因owner~=handler不受影响）。
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			c:RegisterEffect(e1)
		end
	end
end
