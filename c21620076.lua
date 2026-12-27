--ペインペインター
-- 效果：
-- 这张卡的卡名只要在场上表侧表示存在当作「僵尸带菌者」使用。此外，1回合1次，选择这张卡以外的自己场上最多2只不死族怪兽才能发动。选择的怪兽的等级直到结束阶段时变成2星。把这个效果适用的怪兽作为同调素材的场合，不是不死族怪兽的同调召唤不能使用。
function c21620076.initial_effect(c)
	-- 适用永续规则：只要在场上表侧表示存在，这张卡的卡名当作「僵尸带菌者」（33420078）使用
	aux.EnableChangeCode(c,33420078)
	-- 此外，1回合1次，选择这张卡以外的自己场上最多2只不死族怪兽才能发动。选择的怪兽的等级直到结束阶段时变成2星。把这个效果适用的怪兽作为同调素材的场合，不是不死族怪兽的同调召唤不能使用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(21620076,0))  --"等级变化"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c21620076.lvtg)
	e2:SetOperation(c21620076.lvop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数lvfilter：筛选表侧表示、不死族、有等级（排除超量/连接等）且当前等级不是2星的怪兽
function c21620076.lvfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_ZOMBIE) and not c:IsLevel(2) and c:IsLevelAbove(1)
end
-- 定义②效果的对象校验与选取函数lvtg；【脚本缺陷 YGO304】第20行chkc分支缺少chkc~=e:GetHandler()排除自身，与第21/23行不一致，暗迁士等转对象效果可能将对象转移至本卡自身
function c21620076.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 YGO304】对象转移校验if chkc分支缺少chkc~=e:GetHandler()排除自身（而同函数Duel.IsExistingTarget和Duel.SelectTarget均排除了e:GetHandler()），由于本卡自身是表侧不死族且非2星时满足lvfilter，若对方发动暗迁士等转对象效果将对象转移到本卡自身，chkc会错误返回true，违背「这张卡以外的」卡文限制；应补充chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c21620076.lvfilter(chkc) end
	-- 发动条件检查：确认除本卡外自己主要/额外怪兽区至少存在1只满足lvfilter且能成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c21620076.lvfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择提示信息「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择本卡以外自己场上1到2只满足lvfilter的不死族怪兽作为对象
	Duel.SelectTarget(tp,c21620076.lvfilter,tp,LOCATION_MZONE,0,1,2,e:GetHandler())
end
-- 定义②效果的处理函数lvop：对仍与本效果有联系且表侧表示的对象怪兽逐个赋予等级变成2星及同调素材限制效果（均持续至结束阶段）
function c21620076.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象卡片组，并筛选出仍与本效果保持联系的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local tc=g:GetFirst()
	while tc do
		if tc:IsFaceup() then
			-- 选择的怪兽的等级直到结束阶段时变成2星。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(2)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- 把这个效果适用的怪兽作为同调素材的场合，不是不死族怪兽的同调召唤不能使用。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e2:SetValue(c21620076.synlimit)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
		end
		tc=g:GetNext()
	end
end
-- 定义同调素材限制函数synlimit：若目标同调怪兽c不是不死族，则禁止该怪兽作为其同调素材（若c为nil则返回false）
function c21620076.synlimit(e,c)
	if not c then return false end
	return not c:IsRace(RACE_ZOMBIE)
end
