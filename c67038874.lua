--スクラップ・マインドリーダー
-- 效果：
-- 这张卡在墓地存在的场合，自己的主要阶段2才能发动1次。选择「废铁读心者」以外的自己场上表侧表示存在的1只名字带有「废铁」的怪兽破坏，这张卡从墓地特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合从游戏中除外。把这张卡作为同调素材的场合，其他的同调素材怪兽必须全部是名字带有「废铁」的怪兽。
function c67038874.initial_effect(c)
	-- 这张卡在墓地存在的场合，自己的主要阶段2才能发动1次。选择「废铁读心者」以外的自己场上表侧表示存在的1只名字带有「废铁」的怪兽破坏，这张卡从墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(67038874,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCondition(c67038874.condition)
	-- 【真实脚本缺陷 / YGO301】效果e1绑定的目标函数c67038874.target调用了Duel.IsExistingTarget与Duel.SelectTarget，且官方FAQ明确裁定此效果为取对象效果，但e1注册时漏调了e1:SetProperty(EFFECT_FLAG_CARD_TARGET)（target函数亦缺chkc对象转移校验）。导致引擎及连锁效果不会将该效果识别为取对象效果，影响抗取对象、对象转移等规则交互。
	e1:SetTarget(c67038874.target)
	e1:SetOperation(c67038874.operation)
	c:RegisterEffect(e1)
	-- 把这张卡作为同调素材的场合，其他的同调素材怪兽必须全部是名字带有「废铁」的怪兽。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TUNER_MATERIAL_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetTarget(c67038874.synlimit)
	c:RegisterEffect(e2)
end
-- e1效果的发动条件：检查当前阶段是否为主要阶段2
function c67038874.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前阶段（Duel.GetCurrentPhase()）是否等于PHASE_MAIN2
	return Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- e1效果的过滤函数：筛选表侧表示、「废铁」字段（0x24）且卡名不是「废铁读心者」（67038874）的怪兽
function c67038874.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x24) and not c:IsCode(67038874)
end
-- e1效果的目标函数：检查是否存在符合条件的对象怪兽以及自身能否被特殊召唤（因e1漏设EFFECT_FLAG_CARD_TARGET，此处亦缺少chkc参数与校验）
function c67038874.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否存在至少1只除「废铁读心者」外的表侧表示「废铁」怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c67038874.filter,tp,LOCATION_MZONE,0,1,nil)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向操作者tp发送选择提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让操作者tp在自己怪兽区域选择1只除「废铁读心者」外的表侧表示「废铁」怪兽作为对象
	local g=Duel.SelectTarget(tp,c67038874.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：破坏对象怪兽g（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：将这张卡特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- e1效果的处理函数：确认自身及对象怪兽仍有关联且为表侧表示后，破坏对象怪兽并将自身从墓地特殊召唤，同时赋予离场除外效果
function c67038874.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 确认这张卡仍与效果有关联、对象怪兽tc为表侧表示且仍有关联，并将其用效果破坏
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0
		-- 破坏成功后，将这张卡以表侧表示从墓地特殊召唤到自己场上
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合从游戏中除外。（附带e2的同调素材限制定义）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
-- 同调素材限制函数：仅允许其他同调素材为「废铁」怪兽（字段0x24）
function c67038874.synlimit(e,c)
	return c:IsSetCard(0x24)
end
