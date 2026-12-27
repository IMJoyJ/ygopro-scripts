--パワーカプセル
-- 效果：
-- 选择自己场上表侧表示存在的1只「胜利蛇XX03」发动。从「胜利蛇XX03」的效果选择1个，作为这张卡的效果适用。
function c54289683.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只「胜利蛇XX03」发动。从「胜利蛇XX03」的效果选择1个，作为这张卡的效果适用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c54289683.target)
	e1:SetOperation(c54289683.operation)
	c:RegisterEffect(e1)
end
-- 定义对象过滤函数：筛选表侧表示且卡名为「胜利蛇XX03」（93130021）的怪兽。
function c54289683.filter(c)
	return c:IsFaceup() and c:IsCode(93130021)
end
-- 定义破坏过滤函数：筛选场上表侧表示的魔法·陷阱卡。
function c54289683.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 发动时的目标函数：支持 chkc 对象转移校验，检查并选择自己场上1只表侧表示的「胜利蛇XX03」作为对象。
function c54289683.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c54289683.filter(chkc) end
	-- 发动校验：检查自己场上怪兽区是否存在至少1只表侧表示的「胜利蛇XX03」。
	if chk==0 then return Duel.IsExistingTarget(c54289683.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方玩家发送选择效果对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让己方从自己场上怪兽区选择1只表侧表示的「胜利蛇XX03」作为连锁对象。
	Duel.SelectTarget(tp,c54289683.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：确认对象仍为表侧表示且与效果关联后，判定②破坏和③特召衍生物的可用性，让玩家从「胜利蛇XX03」的可用效果中选择1个适用。
function c54289683.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选中的对象怪兽「胜利蛇XX03」。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	-- 检查除这张卡本身以外，双方场上是否存在至少1张表侧表示的魔法·陷阱卡（判定第2项效果是否可选）。
	local t1=Duel.IsExistingMatchingCard(c54289683.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
	-- 检查自己场上怪兽区是否有空位（用于判定第3项效果是否可选）。
	local t2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方能否将拥有对象「胜利蛇XX03」当前攻击力·守备力·等级·种族·属性的「子机衍生物」（93130022）特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,93130022,0,TYPES_TOKEN_MONSTER,tc:GetAttack(),tc:GetDefense(),tc:GetLevel(),tc:GetRace(),tc:GetAttribute())
	-- 向己方玩家发送选择一个效果适用的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(93130021,0))  --"选择一个效果发动"
	local op=0
	if t1 and t2 then
		-- 当破坏与特召衍生物均可适用时，让玩家在攻击力上升400、破坏表侧表示魔陷、特召子机衍生物三个选项中选择1个。
		op=Duel.SelectOption(tp,aux.Stringid(93130021,1),aux.Stringid(93130021,2),aux.Stringid(93130021,3))  --"这张卡攻击力上升400/表侧表示魔法·陷阱卡破坏/「子机衍生物」特殊召唤"
	elseif t1 then
		-- 当仅破坏效果可适用时，让玩家在攻击力上升400、破坏表侧表示魔陷两个选项中选择1个。
		op=Duel.SelectOption(tp,aux.Stringid(93130021,1),aux.Stringid(93130021,2))  --"这张卡攻击力上升400/表侧表示魔法·陷阱卡破坏"
	elseif t2 then
		-- 当仅特召衍生物可适用时，让玩家在攻击力上升400、特召子机衍生物两个选项中选择1个。
		op=Duel.SelectOption(tp,aux.Stringid(93130021,1),aux.Stringid(93130021,3))  --"这张卡攻击力上升400/「子机衍生物」特殊召唤"
		if op==1 then op=2 end
	else
		-- 当破坏与特召衍生物均不可适用时，仅提示并选择攻击力上升400。
		op=Duel.SelectOption(tp,aux.Stringid(93130021,1))  --"这张卡攻击力上升400"
	end
	if op==1 then
		-- 向己方玩家发送选择要破坏卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让己方从双方场上选择1张表侧表示的魔法·陷阱卡（注：此处未排除正在处理的这张卡本身，若在连锁中未离场理论上是可选目标，与上面t1计算时排除e:GetHandler()不完全一致）。
		local g=Duel.SelectMatchingCard(tp,c54289683.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			-- 为选中的魔法·陷阱卡显示被选中的提示动画。
			Duel.HintSelection(g)
			-- 以效果破坏选中的表侧表示魔法·陷阱卡。
			Duel.Destroy(g,REASON_EFFECT)
		end
	elseif op==2 then
		local atk=tc:GetAttack()
		local def=tc:GetDefense()
		local lv=tc:GetLevel()
		local race=tc:GetRace()
		local att=tc:GetAttribute()
		-- 创建1张「子机衍生物」（93130022）。
		local token=Duel.CreateToken(tp,93130022)
		tc:CreateRelation(token,RESET_EVENT+RESETS_STANDARD)
		-- 以分解步骤在自己场上表侧表示特殊召唤该衍生物（随后附加联动效果再统一完成）。
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		-- 为「子机衍生物」注册始终与对象「胜利蛇XX03」攻击力·守备力相同的效果。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetValue(c54289683.tokenatk)
		e1:SetLabelObject(tc)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e2:SetValue(c54289683.tokendef)
		e2:SetLabelObject(tc)
		token:RegisterEffect(e2,true)
		-- 为「子机衍生物」注册始终与对象「胜利蛇XX03」等级相同的效果。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_CHANGE_LEVEL)
		e3:SetValue(c54289683.tokenlv)
		e3:SetLabelObject(tc)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e3,true)
		-- 为「子机衍生物」注册始终与对象「胜利蛇XX03」种族相同的效果。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_CHANGE_RACE)
		e4:SetValue(c54289683.tokenrace)
		e4:SetLabelObject(tc)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e4,true)
		-- 为「子机衍生物」注册始终与对象「胜利蛇XX03」属性相同的效果。
		local e5=Effect.CreateEffect(c)
		e5:SetType(EFFECT_TYPE_SINGLE)
		e5:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e5:SetValue(c54289683.tokenatt)
		e5:SetLabelObject(tc)
		e5:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e5,true)
		-- 为「子机衍生物」注册当对象「胜利蛇XX03」不在怪兽区表侧表示存在时自我破坏的效果，并完成特殊召唤。
		local e6=Effect.CreateEffect(c)
		e6:SetType(EFFECT_TYPE_SINGLE)
		e6:SetCode(EFFECT_SELF_DESTROY)
		e6:SetCondition(c54289683.tokendes)
		e6:SetLabelObject(tc)
		e6:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e6,true)
		-- 结束分解特殊召唤过程，使刚才特殊召唤的「子机衍生物」正式完成出场。
		Duel.SpecialSummonComplete()
	else
		-- 适用第1项效果：使对象「胜利蛇XX03」的攻击力上升400。（注：第108行含无效的 RESET_DISABLE 标志）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(400)
		-- [真实冗余 / YGO334] 已核对 ocgcore/effect.cpp:629-639：此处 e1 的 owner 是能量胶囊 c、handler 是胜利蛇XX03 tc（owner ~= handler），引擎会执行 reset_level &= ~RESET_DISABLE 强制剥离 RESET_DISABLE。就 OCG 规则而言，由魔法卡赋予的攻击力上升本就不应因怪兽效果被无效而重置，因此引擎实际结算符合规则，但脚本保留 +RESET_DISABLE 属误抄胜利蛇本体的无效死标志，建议移除改为 RESET_EVENT+RESETS_STANDARD 以免误导。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		tc:RegisterEffect(e1)
	end
end
-- 衍生物攻击力数值函数：实时返回其关联的「胜利蛇XX03」当前攻击力。
function c54289683.tokenatk(e,c)
	return e:GetLabelObject():GetAttack()
end
-- 衍生物守备力数值函数：实时返回其关联的「胜利蛇XX03」当前守备力。
function c54289683.tokendef(e,c)
	return e:GetLabelObject():GetDefense()
end
-- 衍生物等级数值函数：实时返回其关联的「胜利蛇XX03」当前等级。
function c54289683.tokenlv(e,c)
	return e:GetLabelObject():GetLevel()
end
-- 衍生物种族数值函数：实时返回其关联的「胜利蛇XX03」当前种族。
function c54289683.tokenrace(e,c)
	return e:GetLabelObject():GetRace()
end
-- 衍生物属性数值函数：实时返回其关联的「胜利蛇XX03」当前属性。
function c54289683.tokenatt(e,c)
	return e:GetLabelObject():GetAttribute()
end
-- 衍生物自我破坏条件函数：当关联的「胜利蛇XX03」与衍生物的关联中断（离开怪兽区或变为里侧表示等）时返回true。
function c54289683.tokendes(e)
	return not e:GetLabelObject():IsRelateToCard(e:GetHandler())
end
