--華麗なる密偵－C
-- 效果：
-- ①：这张卡召唤成功的场合发动。从对方的额外卡组随机1张确认。攻击力2000以上的怪兽的场合，这张卡的攻击力上升1000。攻击力未满2000的怪兽的场合，自己基本分回复那个攻击力的数值。
function c21088856.initial_effect(c)
	-- ①：这张卡召唤成功的场合发动。从对方的额外卡组随机1张确认。攻击力2000以上的怪兽的场合，这张卡的攻击力上升1000。攻击力未满2000的怪兽的场合，自己基本分回复那个攻击力的数值。（脚本缺陷[YGO402]：e1未调用SetCategory，缺少CATEGORY_RECOVER及CATEGORY_ATKCHANGE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(21088856,0))  --"确认额外卡组"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetOperation(c21088856.operation)
	c:RegisterEffect(e1)
end
-- 定义①效果的处理函数：随机确认对方额外卡组1张卡，根据其攻击力是否达到2000执行提升自身攻击力或回复基本分
function c21088856.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方额外卡组中的所有卡片组成卡片组g
	local g=Duel.GetFieldGroup(1-tp,LOCATION_EXTRA,0)
	if g:GetCount()==0 then return end
	-- 洗切对方的额外卡组
	Duel.ShuffleExtra(1-tp)
	local tc=g:RandomSelect(tp,1):GetFirst()
	-- 给己方（tp）确认随机抽出的额外卡组卡片tc
	Duel.ConfirmCards(tp,tc)
	local atk=tc:GetAttack()
	if atk<0 then atk=0 end
	if atk>=2000 then
		local c=e:GetHandler()
		if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
		-- 攻击力2000以上的怪兽的场合，这张卡的攻击力上升1000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	else
		-- 攻击力未满2000的怪兽的场合，使己方回复相当于tc攻击力的基本分（脚本缺陷[YGO402]：e1未设置SetCategory(CATEGORY_RECOVER)，虽因分支取决于随机确认的卡而无法在发动时确定SetOperationInfo，但缺少CATEGORY_RECOVER会导致依赖效果分类判断的交互与AI无法识别其回复效果，应补充SetCategory）
		Duel.Recover(tp,atk,REASON_EFFECT)
	end
	-- 处理结束后再次洗切对方的额外卡组
	Duel.ShuffleExtra(1-tp)
end
